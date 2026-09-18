import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketpulse_store/core/constants/app_strings.dart';
import 'package:marketpulse_store/core/di/store_di.dart';
import 'package:marketpulse_store/core/network/api_client.dart';
import 'package:marketpulse_store/core/services/swr_cache_service.dart';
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
import 'package:marketpulse_store/features/catalog/data/datasources/catalog_local_ds.dart';
import 'package:marketpulse_store/features/catalog/data/datasources/catalog_remote_ds.dart';
import 'package:marketpulse_store/features/catalog/data/repositories/catalog_repository_impl.dart';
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
import 'package:marketpulse_store/main.dart';

void main() {
  testWidgets('Storefront flow adds MOQ SKU to cart and switches navigation tabs cleanly', (tester) async {
    final cache = InMemoryKeyValueCache();
    final client = ApiClient(readToken: () async => null, refreshToken: () async => null);
    client.dio.httpClientAdapter = _FakeOfflineAdapter();
    final authRepo = AuthRepositoryImpl(
      local: AuthLocalDataSourceImpl(cache),
      remote: AuthRemoteDataSourceImpl(client),
    );
    final catalogLocal = CatalogLocalDataSourceImpl(cache);
    final catalogRepo = CatalogRepositoryImpl(
      local: catalogLocal,
      remote: CatalogRemoteDataSourceImpl(client),
    );
    final cartRepo = CartRepositoryImpl(
      local: CartLocalDataSourceImpl(cache),
      remote: CartRemoteDataSourceImpl(client),
    );
    final ordersRepo = OrdersRepositoryImpl(OrdersLocalDataSourceImpl(cache));
    final rfqRepo = RfqRepositoryImpl(
      local: RfqLocalDataSourceImpl(cache),
      remote: RfqRemoteDataSourceImpl(client),
    );

    final deps = StoreDependencies(
      authBloc: AuthBloc(repository: authRepo, signIn: SignInRetailerUseCase(authRepo))
        ..add(const AuthSessionRestored()),
      catalogBloc: CatalogBloc(watchCatalog: WatchCatalogUseCase(catalogRepo))
        ..add(const CatalogStarted()),
      cartBloc: CartBloc(
        repository: cartRepo,
        calculateSummary: const CalculateCartSummaryUseCase(),
        submitOrder: SubmitBulkOrderUseCase(cartRepo),
      )..add(const CartStarted()),
      ordersBloc: OrdersBloc(
        repository: ordersRepo,
        placeOrder: PlaceOrderRecordUseCase(ordersRepo),
      )..add(const OrdersLoaded()),
      rfqBloc: RfqBloc(repository: rfqRepo, sendRfq: SendRfqUseCase(rfqRepo))
        ..add(const RfqStarted()),
      catalogLocalCache: catalogLocal,
    );

    await tester.pumpWidget(MarketPulseApp(deps: deps));
    await tester.pumpAndSettle();

    expect(find.text('Smart Glucose Meter Kit'), findsOneWidget);
    await tester.tap(find.text('+5').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.tabCart));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.submitBulkPo), findsOneWidget);
  });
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
