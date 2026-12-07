import '../network/api_client.dart';
import '../services/swr_cache_service.dart';
import '../../features/auth/data/datasources/auth_local_ds.dart';
import '../../features/auth/data/datasources/auth_remote_ds.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/usecases/sign_in_retailer_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/cart/data/datasources/cart_local_ds.dart';
import '../../features/cart/data/datasources/cart_remote_ds.dart';
import '../../features/cart/data/repositories/cart_repository_impl.dart';
import '../../features/cart/domain/usecases/calculate_cart_summary_usecase.dart';
import '../../features/cart/domain/usecases/submit_bulk_order_usecase.dart';
import '../../features/cart/presentation/bloc/cart_bloc.dart';
import '../../features/catalog/data/datasources/catalog_local_ds.dart';
import '../../features/catalog/data/datasources/catalog_remote_ds.dart';
import '../../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../features/catalog/domain/usecases/watch_catalog_usecase.dart';
import '../../features/catalog/presentation/bloc/catalog_bloc.dart';
import '../../features/orders/data/datasources/orders_local_ds.dart';
import '../../features/orders/data/repositories/orders_repository_impl.dart';
import '../../features/orders/domain/usecases/place_order_record_usecase.dart';
import '../../features/orders/presentation/bloc/orders_bloc.dart';
import '../../features/rfq/data/datasources/rfq_local_ds.dart';
import '../../features/rfq/data/datasources/rfq_remote_ds.dart';
import '../../features/rfq/data/repositories/rfq_repository_impl.dart';
import '../../features/rfq/domain/usecases/send_rfq_usecase.dart';
import '../../features/rfq/presentation/bloc/rfq_bloc.dart';

class StoreDependencies {
  final AuthBloc authBloc;
  final CatalogBloc catalogBloc;
  final CartBloc cartBloc;
  final OrdersBloc ordersBloc;
  final RfqBloc rfqBloc;
  final CatalogRepository catalogRepository;

  const StoreDependencies({
    required this.authBloc,
    required this.catalogBloc,
    required this.cartBloc,
    required this.ordersBloc,
    required this.rfqBloc,
    required this.catalogRepository,
  });

  factory StoreDependencies.createDefault() {
    final cache = InMemoryKeyValueCache();
    final client = ApiClient(
      readToken: () async => null,
      refreshToken: () async => null,
    );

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

    return StoreDependencies(
      authBloc: AuthBloc(
        repository: authRepo,
        signIn: SignInRetailerUseCase(authRepo),
      )..add(const AuthSessionRestored()),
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
      rfqBloc: RfqBloc(
        repository: rfqRepo,
        sendRfq: SendRfqUseCase(rfqRepo),
      )..add(const RfqStarted()),
      catalogRepository: catalogRepo,
    );
  }
}
