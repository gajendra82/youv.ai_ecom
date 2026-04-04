import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../bloc/product_bloc.dart';
import 'shop_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _index = 0;
  bool _productsFetched = false;

  void _goToShop() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, authState) {
        if (authState.isLoggedIn && !_productsFetched) {
          _productsFetched = true;
          context.read<ProductBloc>().add(const ProductsRequested());
          context.read<CartCubit>().fetchCart();
        }
        if (!authState.isLoggedIn) {
          _productsFetched = false;
        }
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final pages = [
      DashboardPage(onNavigateToShop: _goToShop),
      const ShopPage(),
      const CartPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: BlocBuilder<CartCubit, CartState>(
              builder: (context, cartState) {
                return Badge.count(
                  count: cartState.totalItems,
                  isLabelVisible: cartState.totalItems > 0,
                  backgroundColor: AppColors.pink,
                  child: const Icon(Icons.shopping_cart_outlined),
                );
              },
            ),
            selectedIcon: BlocBuilder<CartCubit, CartState>(
              builder: (context, cartState) {
                return Badge.count(
                  count: cartState.totalItems,
                  isLabelVisible: cartState.totalItems > 0,
                  backgroundColor: AppColors.pink,
                  child: const Icon(Icons.shopping_cart),
                );
              },
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
