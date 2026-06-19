import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../address/presentation/cubit/address_cubit.dart';
import '../../../loyalty/presentation/cubit/loyalty_cubit.dart';
import '../../../loyalty/presentation/loyalty_refresh.dart';
import '../../../transactions/presentation/cubit/transaction_cubit.dart';
import '../../../appoinments/presentation/appointments_refresh.dart';
import '../../../appoinments/presentation/cubit/appointment_cubit.dart';
import '../../../appoinments/presentation/pages/appointments_page.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../bloc/product_bloc.dart';
import 'shop_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  static const int appointmentsTabIndex = 3;
  static const int profileTabIndex = 4;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _navAnim;

  void _goToShop() => _onDestinationSelected(1);

  void goToAppointments({String reason = 'dashboard'}) {
    _onDestinationSelected(
      HomeShellPage.appointmentsTabIndex,
      refreshReason: reason,
    );
  }

  void _refreshAppointments({required String reason}) {
    if (!mounted) return;
    refreshAppointmentsIfAuthenticated(context, reason: reason);
  }

  void _refreshLoyalty({required String reason}) {
    if (!mounted) return;
    refreshLoyaltyIfAuthenticated(context, reason: reason);
  }

  void _onDestinationSelected(int index, {String? refreshReason}) {
    if (index == HomeShellPage.appointmentsTabIndex) {
      _refreshAppointments(
        reason: refreshReason ?? 'bottom-nav',
      );
    }
    if (index == HomeShellPage.profileTabIndex) {
      _refreshLoyalty(reason: refreshReason ?? 'bottom-nav');
    }

    if (_index != index) {
      setState(() => _index = index);
    }
  }

  @override
  void initState() {
    super.initState();
    _navAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 250))..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductBloc>().add(const ProductsRequested());
      context.read<CartCubit>().loadLocalCart();
    });
  }

  @override
  void dispose() {
    _navAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, auth) {
        if (!auth.isLoggedIn) {
          context.read<AppointmentCubit>().clearPatientAppointments();
          context.read<AddressCubit>().clearAddresses();
          context.read<TransactionCubit>().clearTransactions();
          context.read<LoyaltyCubit>().clearLoyaltyPoints();
        } else if (_index == HomeShellPage.appointmentsTabIndex &&
            auth.patientId.isNotEmpty) {
          _refreshAppointments(reason: 'auth-login');
        } else if (_index == HomeShellPage.profileTabIndex &&
            auth.patientId.isNotEmpty) {
          _refreshLoyalty(reason: 'auth-login');
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: _index,
          children: [
            DashboardPage(
              onNavigateToShop: _goToShop,
              onNavigateToAppointments: () =>
                  goToAppointments(reason: 'dashboard'),
            ),
            const ShopPage(),
            CartPage(onBrowseShop: _goToShop),
            AppointmentsPage(
              isActive: _index == HomeShellPage.appointmentsTabIndex,
            ),
            ProfilePage(
              isActive: _index == HomeShellPage.profileTabIndex,
            ),
          ],
        ),
        bottomNavigationBar: _PremiumNavBar(
          selectedIndex: _index,
          onDestinationSelected: _onDestinationSelected,
        ),
      ),
    );
  }
}

// ─── Premium Navigation Bar ───────────────────────────────────────────────────

class _PremiumNavBar extends StatelessWidget {
  const _PremiumNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final void Function(int index, {String? refreshReason}) onDestinationSelected;

  static const _items = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.storefront_outlined, activeIcon: Icons.storefront_rounded, label: 'Shop'),
    _NavItem(icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag_rounded, label: 'Cart'),
    _NavItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month_rounded, label: 'Appts'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final w = MediaQuery.of(context).size.width;
    final compact = w < 430;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.hairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: compact ? 10 : 14,
            right: compact ? 10 : 14,
            top: compact ? 8 : 10,
            bottom: bottomPad > 0 ? 0 : (compact ? 8 : 10),
          ),
          child: Row(
            children: _items.asMap().entries.map((e) {
              final i = e.key;
              final active = i == selectedIndex;
              return Expanded(
                child: _NavBarItem(
                  item: e.value,
                  active: active,
                  compact: compact,
                  onTap: () => onDestinationSelected(i),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.active,
    required this.compact,
    required this.onTap,
  });
  final _NavItem item;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: compact ? 9 : 10,
          height: 1.0,
          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          color: active ? AppColors.text : AppColors.subText,
        );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: compact ? 40 : 44,
            height: compact ? 32 : 34,
            decoration: BoxDecoration(
              color: active ? AppColors.tint : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              active ? item.activeIcon : item.icon,
              size: compact ? 19 : 20,
              color: active ? AppColors.text : AppColors.subText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
