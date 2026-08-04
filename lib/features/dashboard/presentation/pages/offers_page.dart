import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/offer_model.dart';
import '../../data/services/offer_api.dart';

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  List<OfferModel> _offers = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final api = OfferApi(context.read<ApiClient>());
    final offers = await api.getOffers();
    if (!mounted) return;
    setState(() {
      _offers = offers;
      _loading = false;
    });
  }

  Future<void> _openLink(String url) async {
    if (url.trim().isEmpty) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Offers', style: YouvText.subtitle(context)),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryDeep,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primaryDeep,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Today\'s best beauty offers',
              style: YouvText.display(context)?.copyWith(
                fontSize: 28,
                color: AppColors.primaryDeep,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Discover exclusive deals, banner promotions, and limited-time codes.',
              style: YouvText.meta(context)?.copyWith(
                color: AppColors.subText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Featured offers',
              style: YouvText.subtitle(context)?.copyWith(fontSize: 17),
            ),
            const SizedBox(height: 12),
            if (_loading)
              ...List.generate(
                3,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    height: 168,
                    decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                  ),
                ),
              )
            else if (_offers.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: YouvSurfaces.card(radius: YouvRadii.xl),
                child: Text(
                  'No offers available right now.',
                  style: YouvText.meta(context),
                ),
              )
            else
              ..._offers.map(
                (offer) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _OfferBannerCard(
                    offer: offer,
                    onTap: () {
                      _showOfferDetails(context, offer);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOfferDetails(BuildContext context, OfferModel offer) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OfferDetailsSheet(
        offer: offer,
        onOpenLink: offer.linkUrl.isEmpty ? null : () => _openLink(offer.linkUrl),
      ),
    );
  }
}

class _OfferBannerCard extends StatelessWidget {
  const _OfferBannerCard({required this.offer, this.onTap});

  final OfferModel offer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: Colors.white,
                child: offer.imageUrl.isNotEmpty
                    ? Image.network(
                        offer.imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Container(color: AppColors.tint),
                      )
                    : Container(color: AppColors.tint),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (offer.discountLabel.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          offer.discountLabel,
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.primaryDeep,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (offer.title.isNotEmpty)
                      Text(
                        offer.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.subtitle(context)?.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (offer.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        offer.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                    if (offer.couponCode.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Code: ${offer.couponCode}',
                        style: YouvText.meta(context)?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferDetailsSheet extends StatelessWidget {
  const _OfferDetailsSheet({required this.offer, this.onOpenLink});

  final OfferModel offer;
  final VoidCallback? onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.hairline,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (offer.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 1.9,
                child: Image.network(
                  offer.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Container(color: AppColors.tint),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            offer.title,
            style: YouvText.subtitle(context)?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep,
            ),
          ),
          if (offer.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              offer.description,
              style: YouvText.body(context)?.copyWith(height: 1.5),
            ),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (offer.discountLabel.isNotEmpty)
                _MetaPill(label: offer.discountLabel),
              if (offer.couponCode.isNotEmpty)
                _MetaPill(label: 'Code: ${offer.couponCode}'),
              if (offer.minOrderAmount > 0)
                _MetaPill(label: 'Min order ₹${offer.minOrderAmount.toStringAsFixed(0)}'),
              if (offer.maxDiscountAmount > 0)
                _MetaPill(label: 'Max discount ₹${offer.maxDiscountAmount.toStringAsFixed(0)}'),
            ],
          ),
          if (offer.validityLabel.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              offer.validityLabel,
              style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
            ),
          ],
          if (offer.product != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: YouvSurfaces.card(radius: YouvRadii.l),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: offer.product!.imageUrl.isNotEmpty
                        ? Image.network(
                            offer.product!.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(Icons.spa_outlined),
                          )
                        : const Icon(Icons.spa_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.product!.name,
                          style: YouvText.meta(context)?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        if (offer.product!.category.isNotEmpty)
                          Text(
                            offer.product!.category,
                            style: YouvText.meta(context)?.copyWith(
                              color: AppColors.subText,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (onOpenLink != null) ...[
            const SizedBox(height: 18),
            YouvPrimaryButton(label: 'Open offer link', onTap: onOpenLink!),
          ],
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: YouvText.meta(context)?.copyWith(
          color: AppColors.primaryDeep,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
