import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../address/presentation/pages/saved_addresses_page.dart';
import '../../../loyalty/data/models/loyalty_transaction_model.dart';
import '../../../loyalty/presentation/cubit/loyalty_cubit.dart';
import '../../../loyalty/presentation/loyalty_refresh.dart';
import '../../../transactions/presentation/pages/transaction_history_page.dart';
import '../bloc/auth_cubit.dart';
import 'login_page.dart';

extension _ProfileText on BuildContext {
  TextStyle pt({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return Theme.of(this).textTheme.bodyLarge!.copyWith(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.isActive = true});

  /// True when this tab is the visible child of [IndexedStack].
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (!state.isLoggedIn) return _LoggedOutView();
        return _LoggedInView(state: state, isActive: isActive);
      },
    );
  }
}

// ─── Logged-Out View ──────────────────────────────────────────────────────────

class _LoggedOutView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 48,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'You\'re not signed in',
                  style: YouvText.title(context),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to manage your appointments,\norders, and loyalty rewards.',
                  textAlign: TextAlign.center,
                  style: YouvText.meta(context)
                      ?.copyWith(color: AppColors.subText, height: 1.5),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 220,
                  child: YouvPrimaryButton(
                    label: 'Sign in',
                    onTap: () => LoginPage.show(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Logged-In View ───────────────────────────────────────────────────────────

class _LoggedInView extends StatefulWidget {
  const _LoggedInView({
    required this.state,
    required this.isActive,
  });

  final AuthState state;
  final bool isActive;

  @override
  State<_LoggedInView> createState() => _LoggedInViewState();
}

String _loyaltyTierLabel(int availablePoints) =>
    availablePoints >= 2000 ? 'Gold' : 'Silver';

class _LoggedInViewState extends State<_LoggedInView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const int _redeemPoints = 100;
  int _redeemAmount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onBecameVisible(reason: 'initial-active'),
      );
    }
  }

  @override
  void didUpdateWidget(covariant _LoggedInView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onBecameVisible(reason: 'tab-visible'),
      );
    }
    if (widget.state.patientId != oldWidget.state.patientId &&
        widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onBecameVisible(reason: 'patient-changed'),
      );
    }
  }

  void _onBecameVisible({required String reason}) {
    if (!mounted || !widget.isActive) return;
    refreshLoyaltyIfAuthenticated(context, reason: reason);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Profile',
                        style:
                            YouvText.display(context)?.copyWith(fontSize: 30),
                      ),
                    ),
                    YouvIconButton(
                      icon: Icons.settings_outlined,
                      onTap: () => _showSettingsSheet(
                        context,
                        state: widget.state,
                        onEditProfile: () => _showEditProfileSheet(
                          context,
                          state: widget.state,
                        ),
                      ),
                      semanticLabel: 'Settings',
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: BlocBuilder<LoyaltyCubit, LoyaltyState>(
                builder: (context, loyaltyState) {
                  final tier = loyaltyState.points != null
                      ? _loyaltyTierLabel(loyaltyState.points!.availablePoints)
                      : 'Member';

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                        child: _ProfileCard(
                          state: widget.state,
                          tier: tier,
                          onEdit: () => _showEditProfileSheet(
                            context,
                            state: widget.state,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildLoyaltySection(loyaltyState),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _ProfileActionCards(
                          availablePoints:
                              loyaltyState.points?.availablePoints ?? 0,
                          onRedeemTap: () {
                            // Scroll focus: open redeem chips via snack / select default
                            final pts =
                                loyaltyState.points?.availablePoints ?? 0;
                            final max =
                                (pts ~/ _redeemPoints) * _redeemPoints;
                            if (max >= _redeemPoints) {
                              setState(() => _redeemAmount = _redeemPoints);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Redeeming $_redeemPoints pts = ₹${_redeemPoints ~/ 10} off at checkout',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Not enough points to redeem yet.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                          onOrdersTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const TransactionHistoryPage(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _RedeemSection(
                          availablePoints:
                              loyaltyState.points?.availablePoints ?? 0,
                          redeemPoints: _redeemPoints,
                          redeemAmount: _redeemAmount,
                          onRedeem: (pts) {
                            setState(() => _redeemAmount = pts);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  pts > 0
                                      ? 'Redeeming $pts pts = ₹${pts ~/ 10} off at checkout'
                                      : 'Redemption cleared',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          decoration: YouvSurfaces.inset(radius: YouvRadii.m),
                          child: TabBar(
                            controller: _tabController,
                            onTap: (_) => setState(() {}),
                            indicator: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(YouvRadii.m),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            dividerColor: Colors.transparent,
                            labelColor: Colors.white,
                            unselectedLabelColor: AppColors.subText,
                            labelStyle: context.pt(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            unselectedLabelStyle: context.pt(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                            tabs: const [
                              Tab(text: 'Points History'),
                              Tab(text: 'Account'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: _tabController,
                        builder: (context, child) => _tabController.index == 0
                            ? _PointsHistoryTab(
                                transactions: loyaltyState
                                        .points?.recentTransactions ??
                                    const [],
                                loading: loyaltyState.loading,
                              )
                            : _AccountTab(
                                state: widget.state,
                                onEditProfile: () => _showEditProfileSheet(
                                  context,
                                  state: widget.state,
                                ),
                                onOpenSettings: () => _showSettingsSheet(
                                  context,
                                  state: widget.state,
                                  onEditProfile: () => _showEditProfileSheet(
                                    context,
                                    state: widget.state,
                                  ),
                                ),
                              ),
                      ),
                      // Clear floating bottom nav (extendBody: true).
                      SizedBox(
                        height: MediaQuery.of(context).padding.bottom + 100,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoyaltySection(LoyaltyState loyaltyState) {
    if (loyaltyState.loading && loyaltyState.points == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (loyaltyState.error != null && loyaltyState.points == null) {
      return _LoyaltyErrorCard(
        message: loyaltyState.error!,
        onRetry: () => _onBecameVisible(reason: 'retry'),
      );
    }

    final loyalty = loyaltyState.points;
    if (loyalty == null) {
      return _LoyaltyErrorCard(
        message: 'Loyalty data is unavailable.',
        onRetry: () => _onBecameVisible(reason: 'retry-empty'),
      );
    }

    return _LoyaltyCard(
      availablePoints: loyalty.availablePoints,
      totalPoints: loyalty.totalPoints,
      pendingRequestPoints: loyalty.pendingRequestPoints,
      tier: _loyaltyTierLabel(loyalty.availablePoints),
    );
  }
}

// ─── Profile quick action cards ───────────────────────────────────────────────

class _ProfileActionCards extends StatelessWidget {
  const _ProfileActionCards({
    required this.availablePoints,
    required this.onRedeemTap,
    required this.onOrdersTap,
  });

  final int availablePoints;
  final VoidCallback onRedeemTap;
  final VoidCallback onOrdersTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.redeem_rounded,
            title: 'Redeem points',
            subtitle: '$availablePoints pts ready',
            accent: AppColors.gold,
            onTap: onRedeemTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            icon: Icons.receipt_long_rounded,
            title: 'Order history',
            subtitle: 'View past orders',
            accent: AppColors.primaryDeep,
            onTap: onOrdersTap,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(YouvRadii.l),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(YouvRadii.l),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: YouvText.meta(context)?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'Open',
                    style: YouvText.meta(context)?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: accent),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Profile Card ─────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.state,
    required this.tier,
    required this.onEdit,
  });

  final AuthState state;
  final String tier;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: YouvSurfaces.card(
        shadows: context.youv.shadowSoft,
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Center(
                  child: Text(
                    state.name.isNotEmpty
                        ? state.name[0].toUpperCase()
                        : '?',
                    style: context.pt(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.goldDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    tier,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.name,
                  style: YouvText.subtitle(context)?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  state.email,
                  style: YouvText.meta(context)?.copyWith(
                    color: AppColors.subText,
                  ),
                ),
                if (state.phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    state.phone,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 12,
                      color: AppColors.subText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            color: AppColors.subText,
            onPressed: onEdit,
            tooltip: 'Edit profile',
          ),
        ],
      ),
    );
  }
}

// ─── Loyalty Card ─────────────────────────────────────────────────────────────

class _LoyaltyCard extends StatelessWidget {
  const _LoyaltyCard({
    required this.availablePoints,
    required this.totalPoints,
    required this.pendingRequestPoints,
    required this.tier,
  });

  final int availablePoints;
  final int totalPoints;
  final int pendingRequestPoints;
  final String tier;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(YouvRadii.l),
        boxShadow: context.youv.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.diamond_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'youV Loyalty',
                    style: context.pt(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFD700),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$tier Member',
                      style: context.pt(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            availablePoints.toString(),
            style: context.pt(
              fontSize: 44,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          Text(
            'available points',
            style: context.pt(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _LoyaltyStatChip(
                icon: Icons.savings_outlined,
                label: 'Total: $totalPoints',
              ),
              const SizedBox(width: 10),
              _LoyaltyStatChip(
                icon: Icons.hourglass_empty_rounded,
                label: 'Pending: $pendingRequestPoints',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoyaltyErrorCard extends StatelessWidget {
  const _LoyaltyErrorCard({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: YouvSurfaces.card(
        border: const BorderSide(color: AppColors.hairline),
        shadows: context.youv.shadowSoft,
      ),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.pt(
              fontSize: 13,
              color: AppColors.subText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _LoyaltyStatChip extends StatelessWidget {
  const _LoyaltyStatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.pt(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Redeem Section ───────────────────────────────────────────────────────────

class _RedeemSection extends StatelessWidget {
  const _RedeemSection({
    required this.availablePoints,
    required this.redeemPoints,
    required this.redeemAmount,
    required this.onRedeem,
  });

  final int availablePoints;
  final int redeemPoints;
  final int redeemAmount;
  final void Function(int) onRedeem;

  int get maxRedeemable => (availablePoints ~/ redeemPoints) * redeemPoints;

  @override
  Widget build(BuildContext context) {
    final rupees = redeemAmount ~/ 10;
    final isActive = redeemAmount > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: YouvSurfaces.card(
        border: BorderSide(
          color: isActive ? AppColors.primary : AppColors.hairline,
          width: isActive ? 1.5 : 1,
        ),
        shadows: context.youv.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryDeep,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.redeem_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Redeem points',
                      style: YouvText.subtitle(context)?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Use points to get instant discount',
                      style: context.pt(
                        fontSize: 11,
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '−₹$rupees',
                    style: YouvText.meta(context)?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Quick-select chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (maxRedeemable >= 100)
                _RedeemChip(
                  pts: 100,
                  selected: redeemAmount == 100,
                  onTap: () => onRedeem(redeemAmount == 100 ? 0 : 100),
                ),
              if (maxRedeemable >= 200)
                _RedeemChip(
                  pts: 200,
                  selected: redeemAmount == 200,
                  onTap: () => onRedeem(redeemAmount == 200 ? 0 : 200),
                ),
              if (maxRedeemable >= 500)
                _RedeemChip(
                  pts: 500,
                  selected: redeemAmount == 500,
                  onTap: () => onRedeem(redeemAmount == 500 ? 0 : 500),
                ),
              _RedeemChip(
                pts: maxRedeemable,
                label: 'Max ($maxRedeemable)',
                selected: redeemAmount == maxRedeemable,
                onTap: () =>
                    onRedeem(redeemAmount == maxRedeemable ? 0 : maxRedeemable),
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.mauveLight.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.deepBrick,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Deducting $redeemAmount points = ₹$rupees discount applied at checkout.',
                      style: context.pt(
                        fontSize: 12,
                        color: AppColors.deepBrick,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => onRedeem(0),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.deepBrick,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RedeemChip extends StatelessWidget {
  const _RedeemChip({
    required this.pts,
    required this.selected,
    required this.onTap,
    this.label,
  });

  final int pts;
  final bool selected;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.hairline,
          ),
        ),
        child: Text(
          label ?? '$pts pts',
          style: context.pt(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }
}

// ─── Points History Tab ───────────────────────────────────────────────────────

class _PointsHistoryTab extends StatelessWidget {
  const _PointsHistoryTab({
    required this.transactions,
    required this.loading,
  });

  final List<LoyaltyTransactionModel> transactions;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: YouvSurfaces.card(shadows: context.youv.shadowSoft),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Row(
                children: [
                  Text(
                    'Transaction history',
                    style: YouvText.subtitle(context)?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (loading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${transactions.length} entries',
                        style: context.pt(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (transactions.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 36,
                      color: AppColors.subText.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No points history yet',
                      style: YouvText.subtitle(context)?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your earned and redeemed points will appear here.',
                      textAlign: TextAlign.center,
                      style: context.pt(
                        fontSize: 12,
                        color: AppColors.subText,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...transactions.asMap().entries.map((entry) {
                final i = entry.key;
                final tx = entry.value;
                return Column(
                  children: [
                    _TransactionRow(transaction: tx),
                    if (i < transactions.length - 1)
                      const Divider(height: 1, indent: 18, endIndent: 18),
                  ],
                );
              }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final LoyaltyTransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    final isEarned = transaction.isEarned;
    final color = isEarned ? AppColors.success : AppColors.primary;
    final bgColor =
        isEarned ? AppColors.success.withValues(alpha: 0.10) : AppColors.surfaceMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isEarned
                  ? Icons.add_circle_outline_rounded
                  : Icons.remove_circle_outline_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: context.pt(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.date,
                  style: context.pt(
                    fontSize: 11,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isEarned ? '+' : '−'}${transaction.points}',
            style: context.pt(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Account Tab ─────────────────────────────────────────────────────────────

class _AccountTab extends StatelessWidget {
  const _AccountTab({
    required this.state,
    required this.onEditProfile,
    required this.onOpenSettings,
  });

  final AuthState state;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _InfoTile(icon: Icons.person_outline, label: 'Full Name', value: state.name),
          _InfoTile(icon: Icons.email_outlined, label: 'Email', value: state.email),
          _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: state.phone),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.edit_outlined,
            label: 'Edit profile',
            onTap: onEditProfile,
          ),
          _MenuTile(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: onOpenSettings,
          ),
          _MenuTile(
            icon: Icons.location_on_outlined,
            label: 'Saved Addresses',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SavedAddressesPage(),
                ),
              );
            },
          ),
          _MenuTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            onTap: onOpenSettings,
          ),
          _MenuTile(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Support will be available soon.')),
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: Text(
              'Sign Out',
              style: context.pt(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign Out',
          style: context.pt(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: context.pt(color: AppColors.subText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: context.pt(color: AppColors.subText),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              context.read<AuthCubit>().logout();
              Navigator.of(ctx).pop();
            },
            child: Text(
              'Sign Out',
              style: context.pt(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: AppColors.text),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.pt(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subText,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty ? value : '—',
                  style: context.pt(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border, width: 0.8),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.mauveLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: AppColors.deepBrick),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: context.pt(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.subText,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Profile sheets ───────────────────────────────────────────────────────────

Future<void> _showEditProfileSheet(
  BuildContext context, {
  required AuthState state,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(YouvRadii.l)),
    ),
    builder: (_) => _EditProfileSheet(state: state),
  );
}

void _showSettingsSheet(
  BuildContext context, {
  required AuthState state,
  required VoidCallback onEditProfile,
}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(YouvRadii.l)),
    ),
    builder: (ctx) => _SettingsSheet(onEditProfile: () {
      Navigator.of(ctx).pop();
      onEditProfile();
    }),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.state});

  final AuthState state;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.state.name);
    _emailCtrl = TextEditingController(text: widget.state.email);
    _phoneCtrl = TextEditingController(text: widget.state.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final err = await context.read<AuthCubit>().updateProfile(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          phone: _phoneCtrl.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Edit profile', style: YouvText.title(context)),
            const SizedBox(height: 16),
            _ProfileField(
              controller: _nameCtrl,
              label: 'Full name',
              icon: Icons.person_outline,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: _emailCtrl,
              label: 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter your email';
                if (!v.contains('@')) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _ProfileField(
              controller: _phoneCtrl,
              label: 'Phone',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            YouvPrimaryButton(
              label: _saving ? 'Saving…' : 'Save changes',
              onTap: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: YouvText.body(context),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: AppColors.subText),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YouvRadii.s),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YouvRadii.s),
          borderSide: const BorderSide(color: AppColors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YouvRadii.s),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.onEditProfile});

  final VoidCallback onEditProfile;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.hairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text('Settings', style: YouvText.title(context)),
          const SizedBox(height: 16),
          _SettingsTile(
            icon: Icons.edit_outlined,
            label: 'Edit profile',
            onTap: widget.onEditProfile,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: YouvSurfaces.card(radius: YouvRadii.s),
            child: Row(
              children: [
                const Icon(Icons.notifications_outlined,
                    size: 20, color: AppColors.text),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Push notifications',
                      style: YouvText.body(context)),
                ),
                Switch.adaptive(
                  value: _notifications,
                  activeTrackColor: AppColors.primary,
                  onChanged: (v) => setState(() => _notifications = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            label: 'Privacy policy',
            onTap: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy policy coming soon.')),
              );
            },
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            label: 'About YouV.AI',
            onTap: () {
              Navigator.of(context).pop();
              showAboutDialog(
                context: context,
                applicationName: 'YouV.AI',
                applicationVersion: '1.0.0',
                children: const [
                  Text('Beauty-tech platform for curated skincare and care.'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(YouvRadii.s),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: YouvSurfaces.card(radius: YouvRadii.s),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.text),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: YouvText.body(context))),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.subText, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
