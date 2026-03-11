import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import 'shop_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _index = 0;

  void _goToShop() => setState(() => _index = 1);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(onNavigateToShop: _goToShop),
      const ShopPage(),
      const CartPage(),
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
        ],
      ),
    );
  }
}
