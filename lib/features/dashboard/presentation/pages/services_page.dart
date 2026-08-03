import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../shop/data/models/product_model.dart';
import '../../../shop/presentation/bloc/product_bloc.dart';
import 'service_details_page.dart';

/// Full services catalog backed by `GET /app/services`.
class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<ProductBloc>();
      if (bloc.state.allServices.isEmpty) {
        bloc.add(const ProductsRequested());
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ProductModel> _filter(List<ProductModel> services) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return services;
    return services
        .where((s) {
          return s.title.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q) ||
              s.brand.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  void _openDetail(ProductModel service) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServiceDetailsPage(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Our Services', style: YouvText.subtitle(context)),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state.status == ProductStatus.loading ||
              state.status == ProductStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = state.allServices;
          final visible = _filter(all);

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductBloc>().add(const ProductsRequested());
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search services…',
                        hintStyle: YouvText.meta(context)?.copyWith(
                          color: AppColors.subText,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.subText,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(YouvRadii.m),
                          borderSide:
                              const BorderSide(color: AppColors.hairline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(YouvRadii.m),
                          borderSide:
                              const BorderSide(color: AppColors.hairline),
                        ),
                      ),
                    ),
                  ),
                ),
                if (all.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No services available.',
                        style: YouvText.meta(context),
                      ),
                    ),
                  )
                else if (visible.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No services match your search.',
                        style: YouvText.meta(context),
                      ),
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: Text(
                        '${visible.length} service${visible.length == 1 ? '' : 's'}',
                        style: YouvText.meta(context)?.copyWith(
                          color: AppColors.subText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final service = visible[i];
                        return _ServiceListCard(
                          service: service,
                          onTap: () => _openDetail(service),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ServiceListCard extends StatelessWidget {
  const _ServiceListCard({
    required this.service,
    required this.onTap,
  });

  final ProductModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumb = service.galleryImages.isNotEmpty
        ? service.galleryImages.first
        : '';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(YouvRadii.l),
      child: Container(
        decoration: YouvSurfaces.card(
          radius: YouvRadii.l,
          shadows: context.youv.shadowSoft,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 148,
              child: thumb.isEmpty
                  ? Container(
                      color: AppColors.tint,
                      child: const Center(
                        child: Icon(
                          Icons.spa_outlined,
                          size: 36,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    )
                  : Image.network(
                      thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.tint,
                        child: const Center(
                          child: Icon(
                            Icons.spa_outlined,
                            size: 36,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: YouvText.subtitle(context)?.copyWith(fontSize: 16),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (service.price > 0)
                        Text(
                          '₹ ${service.price.toStringAsFixed(0)}',
                          style: YouvText.meta(context)?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepBrick,
                            fontSize: 15,
                          ),
                        ),
                      const Spacer(),
                      Text(
                        'View details',
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.primaryDeep,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
