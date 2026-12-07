import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_strings.dart';
import 'core/di/store_di.dart';
import 'core/theme/app_theme.dart';
import 'features/account/presentation/pages/account_page.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/cart/presentation/pages/cart_page.dart';
import 'features/catalog/domain/repositories/catalog_repository.dart';
import 'features/catalog/presentation/pages/catalog_page.dart';
import 'features/orders/presentation/bloc/orders_bloc.dart';
import 'features/orders/presentation/pages/orders_page.dart';
import 'features/rfq/presentation/pages/rfq_page.dart';

void main() {
  runApp(MarketPulseApp(deps: StoreDependencies.createDefault()));
}

class MarketPulseApp extends StatelessWidget {
  final StoreDependencies deps;

  const MarketPulseApp({super.key, required this.deps});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: deps.authBloc),
        BlocProvider.value(value: deps.catalogBloc),
        BlocProvider.value(value: deps.cartBloc),
        BlocProvider.value(value: deps.ordersBloc),
        BlocProvider.value(value: deps.rfqBloc),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: StoreTheme.darkTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState.session == null) {
              return const LoginPage();
            }
            return StoreShellPage(catalogRepository: deps.catalogRepository);
          },
        ),
      ),
    );
  }
}

class StoreShellPage extends StatefulWidget {
  final CatalogRepository catalogRepository;

  const StoreShellPage({super.key, required this.catalogRepository});

  @override
  State<StoreShellPage> createState() => _StoreShellPageState();
}

class _StoreShellPageState extends State<StoreShellPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cartBadge = context.select((CartBloc b) => b.state.cartById.length);

    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state.orderSubmitted && state.lastSubmittedLines.isNotEmpty) {
          context.read<OrdersBloc>().add(
                OrderPlacedFromCart(
                  poReference: state.lastSubmittedPoRef,
                  lines: state.lastSubmittedLines,
                  payableTotalUsd: state.lastSubmittedTotalUsd,
                ),
              );
          context.read<AuthBloc>().add(OrderCreditCharged(state.lastSubmittedTotalUsd));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.checkoutSuccess)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.appName)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (idx) => setState(() => _tab = idx),
          destinations: [
            const NavigationDestination(icon: Icon(Icons.storefront), label: AppStrings.tabCatalog),
            NavigationDestination(
              icon: Badge.count(
                count: cartBadge,
                isLabelVisible: cartBadge > 0,
                child: const Icon(Icons.shopping_cart),
              ),
              label: AppStrings.tabCart,
            ),
            const NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: AppStrings.tabOrders),
            const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: AppStrings.tabRfq),
            const NavigationDestination(icon: Icon(Icons.business_outlined), label: AppStrings.tabAccount),
          ],
        ),
        body: IndexedStack(
          index: _tab,
          children: [
            const CatalogPage(),
            const CartPage(),
            const OrdersPage(),
            const RfqPage(),
            AccountPage(catalogRepository: widget.catalogRepository),
          ],
        ),
      ),
    );
  }
}
