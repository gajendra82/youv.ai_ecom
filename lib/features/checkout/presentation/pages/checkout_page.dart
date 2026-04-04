import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final List<_Address> _addresses = [
    const _Address(
      label: 'Home',
      name: 'Gajendra',
      line1: '12, Lotus Residency, Sector 5',
      city: 'Jaipur',
      state: 'Rajasthan',
      pincode: '302017',
      phone: '9876543210',
    ),
    const _Address(
      label: 'Office',
      name: 'Gajendra',
      line1: '45, Tech Park, MG Road',
      city: 'Bangalore',
      state: 'Karnataka',
      pincode: '560001',
      phone: '9876543210',
    ),
  ];

  int _selectedAddressIndex = 0;

  @override
  Widget build(BuildContext context) {
    final total = context.select((CartCubit cubit) => cubit.state.orderTotal);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const _CheckoutProgress(),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Select delivery address',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ..._addresses.asMap().entries.map((entry) {
                  final i = entry.key;
                  final addr = entry.value;
                  final selected = i == _selectedAddressIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAddressIndex = i),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.roseSoft
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? AppColors.maroon : AppColors.border,
                          width: selected ? 1.5 : 0.8,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Radio<int>(
                            value: i,
                            groupValue: _selectedAddressIndex,
                            activeColor: AppColors.maroon,
                            onChanged: (v) =>
                                setState(() => _selectedAddressIndex = v!),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.maroon
                                            : AppColors.border,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        addr.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.subText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      addr.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  addr.line1,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.subText,
                                  ),
                                ),
                                Text(
                                  '${addr.city}, ${addr.state} – ${addr.pincode}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.subText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Phone: ${addr.phone}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.subText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    side: const BorderSide(color: AppColors.pink),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final newAddr = await showModalBottomSheet<_Address>(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) => const _AddAddressSheet(),
                    );
                    if (newAddr != null) {
                      setState(() {
                        _addresses.add(newAddr);
                        _selectedAddressIndex = _addresses.length - 1;
                      });
                    }
                  },
                  icon: const Icon(
                    Icons.add_circle_outline,
                    size: 22,
                    color: AppColors.pink,
                  ),
                  label: const Text(
                    'Add New Address',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.pink,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(58),
                backgroundColor: AppColors.pink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _addresses.isEmpty
                  ? null
                  : () async {
                      final addr = _addresses[_selectedAddressIndex];
                      final apiClient = context.read<ApiClient>();

                      try {
                        final json = await apiClient.post(
                          ApiConstants.checkout,
                          body: {
                            'payment': {
                              'method': 'card',
                              'provider': 'razorpay',
                              'amount': total,
                            },
                            'shipping_address': {
                              'line1': addr.line1,
                              'city': addr.city,
                              'state': addr.state,
                              'zip': addr.pincode,
                              'country': 'India',
                            },
                          },
                        );

                        if (!context.mounted) return;

                        if (json['success'] == false) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                (json['msg'] as String?) ?? 'Checkout failed',
                              ),
                            ),
                          );
                          return;
                        }
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Checkout error: $e')),
                        );
                        return;
                      }

                      if (!context.mounted) return;
                      context.read<CartCubit>().clear();
                      Navigator.of(context).pushReplacement(
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => _OrderConfirmedPage(
                            total: total,
                            address: _addresses[_selectedAddressIndex],
                          ),
                          transitionsBuilder: (_, anim, __, child) {
                            return FadeTransition(opacity: anim, child: child);
                          },
                          transitionDuration: const Duration(milliseconds: 400),
                        ),
                      );
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Place Order',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 8),
                  const Text('•', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    '₹ ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _line1C = TextEditingController();
  final _cityC = TextEditingController();
  final _stateC = TextEditingController();
  final _pincodeC = TextEditingController();
  final _phoneC = TextEditingController();
  String _label = 'Home';

  @override
  void dispose() {
    _nameC.dispose();
    _line1C.dispose();
    _cityC.dispose();
    _stateC.dispose();
    _pincodeC.dispose();
    _phoneC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Add New Address',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: ['Home', 'Office', 'Other'].map((l) {
                  final selected = _label == l;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(l),
                      selected: selected,
                      selectedColor: AppColors.roseSoft,
                      labelStyle: TextStyle(
                        color: selected ? AppColors.maroon : AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _label = l),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              _buildField(_nameC, 'Full Name', Icons.person_outline),
              _buildField(_line1C, 'Address Line', Icons.location_on_outlined),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      _cityC,
                      'City',
                      Icons.location_city_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildField(_stateC, 'State', Icons.map_outlined),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      _pincodeC,
                      'Pincode',
                      Icons.pin_drop_outlined,
                      keyboard: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildField(
                      _phoneC,
                      'Phone',
                      Icons.phone_outlined,
                      keyboard: TextInputType.phone,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: AppColors.pink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.of(context).pop(
                      _Address(
                        label: _label,
                        name: _nameC.text.trim(),
                        line1: _line1C.text.trim(),
                        city: _cityC.text.trim(),
                        state: _stateC.text.trim(),
                        pincode: _pincodeC.text.trim(),
                        phone: _phoneC.text.trim(),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Save Address',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  const _CheckoutProgress();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const _StepCircle(number: 1, active: true),
          const Expanded(
            child: Divider(color: Color(0xFFA8AAB3), thickness: 2),
          ),
          const _StepCircle(number: 2, active: false),
          const Expanded(
            child: Divider(color: Color(0xFFA8AAB3), thickness: 2),
          ),
          const _StepCircle(number: 3, active: false),
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({required this.number, required this.active});

  final int number;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: active ? AppColors.maroon : const Color(0xFFE0DAD8),
      child: Text(
        '$number',
        style: GoogleFonts.poppins(
          color: active ? Colors.white : AppColors.subText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Address {
  const _Address({
    required this.label,
    required this.name,
    required this.line1,
    required this.city,
    required this.state,
    required this.pincode,
    required this.phone,
  });

  final String label;
  final String name;
  final String line1;
  final String city;
  final String state;
  final String pincode;
  final String phone;
}

// ─── Animated Order Confirmed Page ───────────────────────────────────────────

class _OrderConfirmedPage extends StatefulWidget {
  const _OrderConfirmedPage({required this.total, required this.address});

  final double total;
  final _Address address;

  @override
  State<_OrderConfirmedPage> createState() => _OrderConfirmedPageState();
}

class _OrderConfirmedPageState extends State<_OrderConfirmedPage>
    with TickerProviderStateMixin {
  late final AnimationController _checkController;
  late final AnimationController _contentController;
  late final AnimationController _confettiController;
  late final Animation<double> _checkScale;
  late final Animation<double> _contentSlide;
  late final Animation<double> _contentFade;

  @override
  void initState() {
    super.initState();

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _checkScale = CurvedAnimation(
      parent: _checkController,
      curve: Curves.elasticOut,
    );

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _contentSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );
    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _checkController.forward().then((_) {
      _contentController.forward();
      _confettiController.forward();
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _contentController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _checkScale,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.pink,
                              AppColors.pink.withValues(alpha: 0.7),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.pink.withValues(alpha: 0.35),
                              blurRadius: 30,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _contentController,
                      builder: (_, child) => Opacity(
                        opacity: _contentFade.value,
                        child: Transform.translate(
                          offset: Offset(0, _contentSlide.value),
                          child: child,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Order Confirmed!',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Your order of ₹ ${widget.total.toStringAsFixed(2)} has been placed successfully.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.subText,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.pinkSoft.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  color: AppColors.pink,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Delivering to',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${widget.address.line1}, ${widget.address.city}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 54),
                              backgroundColor: AppColors.pink,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).popUntil((route) => route.isFirst);
                            },
                            child: const Text(
                              'Continue Shopping',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Confetti overlay
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, _) => CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ConfettiPainter(progress: _confettiController.value),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});

  final double progress;
  static final _random = math.Random(42);
  static final List<_ConfettiParticle> _particles = List.generate(
    60,
    (_) => _ConfettiParticle(
      x: _random.nextDouble(),
      speed: 0.3 + _random.nextDouble() * 0.7,
      size: 4 + _random.nextDouble() * 6,
      color: [
        AppColors.maroon,
        AppColors.rose,
        const Color(0xFFE8B4A2),
        const Color(0xFF81C784),
        const Color(0xFFBA68C8),
        const Color(0xFFFFB74D),
      ][_random.nextInt(6)],
      drift: (_random.nextDouble() - 0.5) * 0.3,
      rotation: _random.nextDouble() * math.pi * 2,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in _particles) {
      final y = -20 + size.height * progress * p.speed * 1.2;
      final x =
          size.width * p.x + math.sin(progress * 6 + p.rotation) * 30 * p.drift;
      final paint = Paint()..color = p.color.withValues(alpha: opacity * 0.85);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.rotation * 3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.x,
    required this.speed,
    required this.size,
    required this.color,
    required this.drift,
    required this.rotation,
  });

  final double x;
  final double speed;
  final double size;
  final Color color;
  final double drift;
  final double rotation;
}
