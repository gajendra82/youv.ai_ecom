import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/address_model.dart';
import '../cubit/address_cubit.dart';
import '../widgets/add_address_sheet.dart';

class SavedAddressesPage extends StatefulWidget {
  const SavedAddressesPage({super.key});

  @override
  State<SavedAddressesPage> createState() => _SavedAddressesPageState();
}

class _SavedAddressesPageState extends State<SavedAddressesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AddressCubit>().loadAddresses();
    });
  }

  Future<void> _openAddSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddAddressSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Saved Addresses', style: YouvText.subtitle(context)),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: BlocBuilder<AddressCubit, AddressState>(
        builder: (context, state) {
          if (state.loading && state.addresses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.addresses.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_off_outlined,
                        size: 56, color: AppColors.subText),
                    const SizedBox(height: 12),
                    Text(
                      'No saved addresses',
                      style: YouvText.subtitle(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.error ?? 'Add an address for faster checkout.',
                      textAlign: TextAlign.center,
                      style: YouvText.meta(context),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _openAddSheet,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add address'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<AddressCubit>().loadAddresses(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return _AddressTile(address: address);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        label: const Text('Add address'),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.address});

  final AddressModel address;

  @override
  Widget build(BuildContext context) {
    final label = address.label.isEmpty
        ? 'Address'
        : '${address.label[0].toUpperCase()}${address.label.substring(1)}';

    return Container(
      decoration: YouvSurfaces.card(radius: YouvRadii.l),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: YouvText.meta(context)?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(YouvRadii.pill),
                  ),
                  child: Text(
                    'Default',
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkRose,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (address.name.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              address.name,
              style: YouvText.subtitle(context)?.copyWith(fontSize: 15),
            ),
          ],
          if (address.mobile.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              address.mobile,
              style: YouvText.meta(context)?.copyWith(
                color: AppColors.subText,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(address.formattedSingleLine, style: YouvText.meta(context)),
        ],
      ),
    );
  }
}
