import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/auth_cubit.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (!state.isLoggedIn) return _LoggedOutView();
        return _LoggedInView(state: state);
      },
    );
  }
}

// ─── Logged-Out View ──────────────────────────────────────────────────────────

class _LoggedOutView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    size: 52,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'You\'re not signed in',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkMaroon,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to manage your appointments,\norders, and loyalty rewards.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.subText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepBrick.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(220, 54),
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () => LoginPage.show(context),
                    child: Text(
                      'Sign In',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
  const _LoggedInView({required this.state});

  final AuthState state;

  @override
  State<_LoggedInView> createState() => _LoggedInViewState();
}

class _LoggedInViewState extends State<_LoggedInView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Mock loyalty data
  static const int _totalPoints = 1240;
  static const int _tierThreshold = 2000;
  static const String _tier = 'Silver';
  static const int _redeemPoints = 100;
  int _redeemAmount = 0;

  static const List<_PointTransaction> _history = [
    _PointTransaction(
      type: TransactionType.earned,
      points: 200,
      description: 'Order #ORD-2024-001 purchase',
      date: '20 Apr 2026',
    ),
    _PointTransaction(
      type: TransactionType.earned,
      points: 350,
      description: 'Appointment – Acne Consultation',
      date: '15 Apr 2026',
    ),
    _PointTransaction(
      type: TransactionType.deducted,
      points: 150,
      description: 'Redeemed on Order #ORD-2024-003',
      date: '10 Apr 2026',
    ),
    _PointTransaction(
      type: TransactionType.earned,
      points: 500,
      description: 'Welcome bonus',
      date: '1 Apr 2026',
    ),
    _PointTransaction(
      type: TransactionType.deducted,
      points: 100,
      description: 'Redeemed – Hair Care Kit',
      date: '28 Mar 2026',
    ),
    _PointTransaction(
      type: TransactionType.earned,
      points: 440,
      description: 'Referral reward – Priya K.',
      date: '20 Mar 2026',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
      body: CustomScrollView(
        slivers: [
          // ── App bar ──
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            pinned: false,
            backgroundColor: AppColors.background,
            title: Text(
              'My Profile',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.darkMaroon,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                color: AppColors.subText,
                onPressed: () {},
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              children: [
                // ── Avatar card ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: _ProfileCard(state: widget.state, tier: _tier),
                ),

                const SizedBox(height: 20),

                // ── Loyalty Card ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _LoyaltyCard(
                    points: _totalPoints,
                    tier: _tier,
                    threshold: _tierThreshold,
                  ),
                ),

                const SizedBox(height: 20),

                // ── Redeem points ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _RedeemSection(
                    availablePoints: _totalPoints,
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

                // ── Tabs: History / Account ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.mauveLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      onTap: (_) => setState(() {}),
                      indicator: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.deepBrick,
                      labelStyle: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      unselectedLabelStyle: GoogleFonts.poppins(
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
                      ? _PointsHistoryTab(history: _history)
                      : _AccountTab(state: widget.state),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Profile Card ─────────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.state, required this.tier});

  final AuthState state;
  final String tier;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    state.name.isNotEmpty
                        ? state.name[0].toUpperCase()
                        : '?',
                    style: GoogleFonts.poppins(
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
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  state.email,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.subText,
                  ),
                ),
                if (state.phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    state.phone,
                    style: GoogleFonts.poppins(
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
            color: AppColors.deepBrick,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// ─── Loyalty Card ─────────────────────────────────────────────────────────────

class _LoyaltyCard extends StatelessWidget {
  const _LoyaltyCard({
    required this.points,
    required this.tier,
    required this.threshold,
  });

  final int points;
  final String tier;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    final progress = (points / threshold).clamp(0.0, 1.0);
    final remaining = threshold - points;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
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
                    style: GoogleFonts.poppins(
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
                      style: GoogleFonts.poppins(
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
            points.toString(),
            style: GoogleFonts.poppins(
              fontSize: 44,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          Text(
            'loyalty points',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 20),
          // Progress to next tier
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress to Gold',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    '$remaining pts to go',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withValues(alpha: 0.6),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _LoyaltyStatChip(
                icon: Icons.add_circle_outline,
                label: '10 pts / ₹100 spent',
              ),
              const SizedBox(width: 10),
              _LoyaltyStatChip(
                icon: Icons.redeem_outlined,
                label: '₹1 / 10 pts',
              ),
            ],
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
            style: GoogleFonts.poppins(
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
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? AppColors.deepBrick.withValues(alpha: 0.4)
              : AppColors.border,
          width: isActive ? 1.5 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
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
                  gradient: AppColors.brandGradient,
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
                      'Redeem Points',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkMaroon,
                      ),
                    ),
                    Text(
                      'Use points to get instant discount',
                      style: GoogleFonts.poppins(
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
                    color: AppColors.mauveLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '−₹$rupees',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBrick,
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
                      style: GoogleFonts.poppins(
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
          gradient: selected ? AppColors.brandGradient : null,
          color: selected ? null : AppColors.mauveLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : AppColors.mediumRose.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          label ?? '$pts pts',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.deepBrick,
          ),
        ),
      ),
    );
  }
}

// ─── Points History Tab ───────────────────────────────────────────────────────

class _PointsHistoryTab extends StatelessWidget {
  const _PointsHistoryTab({required this.history});

  final List<_PointTransaction> history;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBrick.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Row(
                children: [
                  Text(
                    'Transaction History',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkMaroon,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mauveLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${history.length} entries',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepBrick,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ...history.asMap().entries.map((entry) {
              final i = entry.key;
              final tx = entry.value;
              return Column(
                children: [
                  _TransactionRow(transaction: tx),
                  if (i < history.length - 1)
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

  final _PointTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isEarned = transaction.type == TransactionType.earned;
    final color = isEarned ? const Color(0xFF2E7D32) : AppColors.deepBrick;
    final bgColor =
        isEarned ? const Color(0xFFE8F5E9) : AppColors.mauveLight;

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
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.date,
                  style: GoogleFonts.poppins(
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
            style: GoogleFonts.poppins(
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
  const _AccountTab({required this.state});

  final AuthState state;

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
            icon: Icons.location_on_outlined,
            label: 'Saved Addresses',
            onTap: () {},
          ),
          _MenuTile(
            icon: Icons.receipt_long_outlined,
            label: 'Order History',
            onTap: () {},
          ),
          _MenuTile(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            onTap: () {},
          ),
          _MenuTile(
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () {},
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              foregroundColor: Colors.red.shade600,
              side: BorderSide(color: Colors.red.shade200),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout_rounded, size: 20),
            label: Text(
              'Sign Out',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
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
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.poppins(color: AppColors.subText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.subText),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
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
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subText,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty ? value : '—',
                  style: GoogleFonts.poppins(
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
                  style: GoogleFonts.poppins(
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

// ─── Data models ─────────────────────────────────────────────────────────────

enum TransactionType { earned, deducted }

class _PointTransaction {
  const _PointTransaction({
    required this.type,
    required this.points,
    required this.description,
    required this.date,
  });

  final TransactionType type;
  final int points;
  final String description;
  final String date;
}
