import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/navigation/shell_navigation.dart';
import '../../../address/presentation/cubit/address_cubit.dart';
import '../../../loyalty/presentation/cubit/loyalty_cubit.dart';
import '../../../loyalty/presentation/loyalty_refresh.dart';
import '../../../transactions/presentation/cubit/order_cubit.dart';
import '../../../transactions/presentation/cubit/transaction_cubit.dart';
import '../../../appoinments/presentation/appointments_refresh.dart';
import '../../../appoinments/presentation/cubit/appointment_cubit.dart';
import '../../../appoinments/presentation/pages/appointments_page.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/pages/profile_page.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../cart/presentation/pages/cart_page.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../video_consultation/presentation/pages/video_consultation_page.dart';
import '../bloc/product_bloc.dart';
import 'shop_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  static const int cartTabIndex = ShellNavigation.cartTabIndex;
  static const int videoTabIndex = ShellNavigation.videoTabIndex;
  static const int appointmentsTabIndex = ShellNavigation.appointmentsTabIndex;
  static const int profileTabIndex = ShellNavigation.profileTabIndex;

  /// Switch to the Cart tab (and pop nested routes first from callers).
  static void goToCart() => ShellNavigation.goToCart();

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

  void goToVideo() => _onDestinationSelected(HomeShellPage.videoTabIndex);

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
    ShellNavigation.switchTab = (index) => _onDestinationSelected(index);
    _navAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductBloc>().add(const ProductsRequested());
      context.read<CartCubit>().loadLocalCart();
    });
  }

  @override
  void dispose() {
    if (ShellNavigation.switchTab != null) {
      ShellNavigation.switchTab = null;
    }
    _navAnim.dispose();
    super.dispose();
  }

  Future<void> _onWillPop() async {
    if (_index != 0) {
      _onDestinationSelected(0);
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Exit app?'),
        content: const Text('Are you sure you want to close YouV.AI?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.subText),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryDeep,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _onWillPop();
      },
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, auth) {
          if (!auth.isLoggedIn) {
            context.read<AppointmentCubit>().clearPatientAppointments();
            context.read<AddressCubit>().clearAddresses();
            context.read<TransactionCubit>().clearTransactions();
            context.read<OrderCubit>().clearOrders();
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
          extendBody: true,
          body: IndexedStack(
            index: _index,
            children: [
              DashboardPage(
                onNavigateToShop: _goToShop,
                onNavigateToAppointments: () =>
                    goToAppointments(reason: 'dashboard'),
                onNavigateToVideo: goToVideo,
              ),
              const ShopPage(),
              CartPage(
                onBrowseShop: _goToShop,
                isActive: _index == HomeShellPage.cartTabIndex,
              ),
              VideoConsultationPage(
                isActive: _index == HomeShellPage.videoTabIndex,
              ),
              AppointmentsPage(
                isActive: _index == HomeShellPage.appointmentsTabIndex,
              ),
              ProfilePage(
                isActive: _index == HomeShellPage.profileTabIndex,
              ),
            ],
          ),
          bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
            buildWhen: (prev, curr) => prev.totalItems != curr.totalItems,
            builder: (context, cartState) {
              return _PremiumNavBar(
                selectedIndex: _index,
                cartCount: cartState.totalItems,
                onDestinationSelected: _onDestinationSelected,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PremiumNavBar extends StatelessWidget {
  const _PremiumNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.cartCount = 0,
  });

  final int selectedIndex;
  final int cartCount;
  final void Function(int index, {String? refreshReason}) onDestinationSelected;

  static const _items = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: 'Shop',
    ),
    _NavItem(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Cart',
    ),
    _NavItem(
      icon: Icons.videocam_outlined,
      activeIcon: Icons.videocam_rounded,
      label: 'Video',
    ),
    _NavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.event_available_rounded,
      label: 'Appts',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(10, 0, 10, bottomPad > 0 ? 8 : 12),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.hairline.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkRose.withValues(alpha: 0.10),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: _items.asMap().entries.map((e) {
            final i = e.key;
            final active = i == selectedIndex;
            return Expanded(
              child: _NavBarItem(
                item: e.value,
                active: active,
                badgeCount: i == HomeShellPage.cartTabIndex ? cartCount : 0,
                onTap: () => onDestinationSelected(i),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.item,
    required this.active,
    required this.onTap,
    this.badgeCount = 0,
  });

  final _NavItem item;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
        decoration: BoxDecoration(
          color: active ? AppColors.tint : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedScale(
                  scale: active ? 1.06 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    active ? item.activeIcon : item.icon,
                    size: active ? 20 : 19,
                    color: active ? AppColors.primaryDeep : AppColors.subText,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDeep,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 9,
                height: 1.0,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.primaryDeep : AppColors.subText,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
}
