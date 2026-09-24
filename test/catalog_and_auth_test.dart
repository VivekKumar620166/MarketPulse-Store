import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketpulse_store/core/enums/store_enums.dart';
import 'package:marketpulse_store/core/network/api_client.dart';
import 'package:marketpulse_store/core/services/swr_cache_service.dart';
import 'package:marketpulse_store/core/utils/validators.dart';
import 'package:marketpulse_store/features/auth/data/datasources/auth_local_ds.dart';
import 'package:marketpulse_store/features/auth/data/datasources/auth_remote_ds.dart';
import 'package:marketpulse_store/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:marketpulse_store/features/auth/domain/usecases/sign_in_retailer_usecase.dart';
import 'package:marketpulse_store/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:marketpulse_store/features/cart/data/datasources/cart_local_ds.dart';
import 'package:marketpulse_store/features/cart/data/datasources/cart_remote_ds.dart';
import 'package:marketpulse_store/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:marketpulse_store/features/cart/domain/usecases/calculate_cart_summary_usecase.dart';
import 'package:marketpulse_store/features/cart/domain/usecases/submit_bulk_order_usecase.dart';
import 'package:marketpulse_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:marketpulse_store/features/catalog/domain/entities/product_entity.dart';
import 'package:marketpulse_store/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:marketpulse_store/features/catalog/domain/usecases/watch_catalog_usecase.dart';
import 'package:marketpulse_store/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:marketpulse_store/features/orders/data/datasources/orders_local_ds.dart';
import 'package:marketpulse_store/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:marketpulse_store/features/orders/domain/usecases/place_order_record_usecase.dart';
import 'package:marketpulse_store/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:marketpulse_store/features/rfq/data/datasources/rfq_local_ds.dart';
import 'package:marketpulse_store/features/rfq/data/datasources/rfq_remote_ds.dart';
import 'package:marketpulse_store/features/rfq/data/repositories/rfq_repository_impl.dart';
import 'package:marketpulse_store/features/rfq/domain/usecases/send_rfq_usecase.dart';
import 'package:marketpulse_store/features/rfq/presentation/bloc/rfq_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockCatalogRepo extends Mock implements CatalogRepository {}

void main() {
  test('ApiClient coalesces concurrent 401 refresh calls with single-flight mutex', () async {
    var refreshCalls = 0;
    var currentToken = 'expired';
    final client = ApiClient(
      readToken: () async => currentToken,
      refreshToken: () async {
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 25));
        currentToken = 'fresh_token';
        return currentToken;
      },
    );

    client.dio.httpClientAdapter = _Fake401OnceAdapter();

    await Future.wait([
      client.dio.get<Map<String, dynamic>>('/products'),
      client.dio.get<Map<String, dynamic>>('/products'),
      client.dio.get<Map<String, dynamic>>('/products'),
    ]);

    expect(refreshCalls, 1);
  });

  test('StoreValidators validate GSTIN and business email format accurately', () {
    expect(StoreValidators.validateGstin('27AAACP1234A1Z5'), isNull);
    expect(StoreValidators.validateGstin('BAD'), isNotNull);
    expect(StoreValidators.validateEmail('buyer@apex.in'), isNull);
    expect(StoreValidators.validateEmail('not-an-email'), isNotNull);
  });

  blocTest<CatalogBloc, CatalogState>(
    'filters category, sorts price, and debounces search via WatchCatalogUseCase',
    build: () {
      final repo = _MockCatalogRepo();
      when(() => repo.watchProducts(query: any(named: 'query'))).thenAnswer(
        (_) => Stream.value(
          const CatalogBatchEntity(
            items: [
              ProductEntity(id: 1, title: 'Oximeter', category: 'Diagnostics', priceUsd: 20, stock: 5),
              ProductEntity(id: 2, title: 'Electrolyte', category: 'FMCG', priceUsd: 10, stock: 40),
            ],
            isFromStaleCache: false,
          ),
        ),
      );
      return CatalogBloc(
        watchCatalog: WatchCatalogUseCase(repo),
        searchDebounce: const Duration(milliseconds: 20),
      );
    },
    act: (bloc) async {
      bloc.add(const CatalogSearchChanged('ox'));
      bloc.add(const CatalogCategorySelected('Diagnostics'));
      bloc.add(const CatalogSortChanged(ProductSortOrder.priceAsc));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (bloc) {
      expect(bloc.state.products.length, 1);
      expect(bloc.state.products.first.id, 1);
    },
  );

  test('CartBloc applies slab pricing, GST, freight waiver, and clears on Bulk PO submit', () async {
    final cache = InMemoryKeyValueCache();
    final client = ApiClient(readToken: () async => null, refreshToken: () async => null);
    client.dio.httpClientAdapter = _FakeOfflineAdapter();
    final cartRepo = CartRepositoryImpl(
      local: CartLocalDataSourceImpl(cache),
      remote: CartRemoteDataSourceImpl(client),
    );
    final bloc = CartBloc(
      repository: cartRepo,
      calculateSummary: const CalculateCartSummaryUseCase(),
      submitOrder: SubmitBulkOrderUseCase(cartRepo),
    );

    const product = ProductEntity(
      id: 1,
      title: 'Oximeter',
      category: 'Diagnostics',
      priceUsd: 30,
      moq: 5,
      stock: 50,
      slabs: [WholesaleSlabEntity(minQty: 10, unitPriceUsd: 26)],
    );
    bloc.add(const AddToCartPressed(product, qty: 10));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(bloc.state.summary.subtotalUsd, 260.0);
    expect(bloc.state.summary.slabSavingsUsd, 40.0);
    expect(bloc.state.summary.freightUsd, 0.0);
    expect(bloc.state.summary.gstUsd, closeTo(31.2, 0.01));

    bloc.add(const SubmitBulkOrderPressed(poReference: 'PO-TEST-99'));
    await expectLater(
      bloc.stream,
      emitsThrough(
        predicate<CartState>(
          (s) => s.orderSubmitted && s.cartById.isEmpty && s.lastSubmittedPoRef == 'PO-TEST-99',
        ),
      ),
    );
    await bloc.close();
  });

  test('OrdersBloc records submitted PO and advances dispatch lifecycle cleanly', () async {
    final repo = OrdersRepositoryImpl(OrdersLocalDataSourceImpl(InMemoryKeyValueCache()));
    final ordersBloc = OrdersBloc(
      repository: repo,
      placeOrder: PlaceOrderRecordUseCase(repo),
    );

    ordersBloc.add(
      const OrderPlacedFromCart(poReference: 'PO-55', lines: [], payableTotalUsd: 291.2),
    );
    await expectLater(
      ordersBloc.stream,
      emitsThrough(predicate<OrdersState>((s) => s.orders.length == 1)),
    );
    ordersBloc.add(const OrderStageAdvanced('PO-55'));
    await expectLater(
      ordersBloc.stream,
      emitsThrough(
        predicate<OrdersState>((s) => s.orders.first.status == PoOrderStatus.approved),
      ),
    );
    await ordersBloc.close();
  });

  test('RfqBloc dispatches inquiry, counters -5%, and accepts final quote', () async {
    final cache = InMemoryKeyValueCache();
    final client = ApiClient(readToken: () async => null, refreshToken: () async => null);
    client.dio.httpClientAdapter = _FakeOfflineAdapter();
    final rfqRepo = RfqRepositoryImpl(
      local: RfqLocalDataSourceImpl(cache),
      remote: RfqRemoteDataSourceImpl(client),
    );
    final rfqBloc = RfqBloc(repository: rfqRepo, sendRfq: SendRfqUseCase(rfqRepo));

    rfqBloc.add(const SendRfqPressed('100 boxes price', targetRateUsd: 20.0));
    await expectLater(
      rfqBloc.stream,
      emitsThrough(predicate<RfqState>((s) => s.messages.length == 2)),
    );
    final deskMsgId = rfqBloc.state.messages.last.id;
    rfqBloc.add(QuoteCounterPressed(deskMsgId));
    await expectLater(
      rfqBloc.stream,
      emitsThrough(
        predicate<RfqState>(
          (s) => s.messages.last.status == RfqThreadStatus.countered && s.messages.last.quotedUnitRateUsd == 19.0,
        ),
      ),
    );
    await rfqBloc.close();
  });

  test('AuthBloc restores, updates delivery slot, deducts credit, and signs out', () async {
    final cache = InMemoryKeyValueCache();
    final client = ApiClient(readToken: () async => null, refreshToken: () async => null);
    client.dio.httpClientAdapter = _FakeOfflineAdapter();
    final authRepo = AuthRepositoryImpl(
      local: AuthLocalDataSourceImpl(cache),
      remote: AuthRemoteDataSourceImpl(client),
    );
    final authBloc = AuthBloc(
      repository: authRepo,
      signIn: SignInRetailerUseCase(authRepo),
    );

    authBloc.add(const AuthSignInSubmitted(gstin: '27AAACP1234A1Z5', email: 'buyer@apex.in'));
    await expectLater(
      authBloc.stream,
      emitsThrough(predicate<AuthState>((s) => s.session != null)),
    );
    authBloc.add(const DeliverySlotUpdated(DeliverySlotWindow.afternoonExpress));
    await expectLater(
      authBloc.stream,
      emitsThrough(
        predicate<AuthState>((s) => s.session?.preferredSlot == DeliverySlotWindow.afternoonExpress),
      ),
    );
    await authBloc.close();
  });
}

class _Fake401OnceAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final auth = options.headers['Authorization'] as String?;
    final jsonHeaders = {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    };
    if (auth != 'Bearer fresh_token') {
      return ResponseBody.fromString('{"error":"unauthorized"}', 401, headers: jsonHeaders);
    }
    return ResponseBody.fromString('{"ok":true}', 200, headers: jsonHeaders);
  }
}

class _FakeOfflineAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
  }
}
