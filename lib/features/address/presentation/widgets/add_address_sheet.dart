import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/address_model.dart';
import '../cubit/address_cubit.dart';

class AddAddressSheet extends StatefulWidget {
  const AddAddressSheet({super.key});

  @override
  State<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _mobileC = TextEditingController();
  final _line1C = TextEditingController();
  final _line2C = TextEditingController();
  final _landmarkC = TextEditingController();
  final _cityC = TextEditingController();
  final _stateC = TextEditingController();
  final _zipC = TextEditingController();
  String _label = 'home';
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final addresses = context.read<AddressCubit>().state.addresses;
      if (addresses.isEmpty) {
        setState(() => _isDefault = true);
      }
    });
  }

  @override
  void dispose() {
    _nameC.dispose();
    _mobileC.dispose();
    _line1C.dispose();
    _line2C.dispose();
    _landmarkC.dispose();
    _cityC.dispose();
    _stateC.dispose();
    _zipC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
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
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Add New Address',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkMaroon,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: ['home', 'office', 'other'].map((l) {
                  final selected = _label == l;
                  final title =
                      '${l[0].toUpperCase()}${l.substring(1)}';
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _label = l),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected ? AppColors.brandGradient : null,
                          color: selected ? null : AppColors.mauveLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color:
                                selected ? Colors.white : AppColors.deepBrick,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              _buildField(_nameC, 'Full Name', Icons.person_outline),
              _buildField(
                _mobileC,
                'Mobile',
                Icons.phone_outlined,
                keyboard: TextInputType.phone,
              ),
              _buildField(
                _line1C,
                'Address Line 1',
                Icons.location_on_outlined,
              ),
              _buildField(
                _line2C,
                'Address Line 2 (optional)',
                Icons.home_outlined,
                required: false,
              ),
              _buildField(
                _landmarkC,
                'Landmark (optional)',
                Icons.place_outlined,
                required: false,
              ),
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
                      _zipC,
                      'Zip Code',
                      Icons.pin_drop_outlined,
                      keyboard: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Country',
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.subText,
                          ),
                          prefixIcon: const Icon(
                            Icons.public_outlined,
                            size: 18,
                            color: AppColors.mediumRose,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                        child: Text(
                          'India',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Set as default address',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                value: _isDefault,
                activeColor: AppColors.deepBrick,
                onChanged: (v) => setState(() => _isDefault = v),
              ),
              const SizedBox(height: 8),
              BlocBuilder<AddressCubit, AddressState>(
                builder: (context, addressState) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.deepBrick.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: addressState.saving
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;

                              final cubit = context.read<AddressCubit>();
                              final address = AddressModel(
                                label: _label,
                                name: _nameC.text.trim(),
                                mobile: _mobileC.text.trim(),
                                addressLine1: _line1C.text.trim(),
                                addressLine2: _line2C.text.trim(),
                                landmark: _landmarkC.text.trim(),
                                city: _cityC.text.trim(),
                                state: _stateC.text.trim(),
                                country: 'India',
                                zipCode: _zipC.text.trim(),
                                isDefault: _isDefault,
                              );

                              final error =
                                  await cubit.createAddress(address);
                              if (!context.mounted) return;

                              if (error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(error)),
                                );
                                return;
                              }

                              Navigator.of(context).pop();
                            },
                      child: Text(
                        addressState.saving ? 'Saving...' : 'Save Address',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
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
    bool required = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.subText,
          ),
          prefixIcon: Icon(icon, size: 18, color: AppColors.mediumRose),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.deepBrick, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
