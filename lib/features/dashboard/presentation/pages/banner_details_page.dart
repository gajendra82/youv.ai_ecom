import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/banner_model.dart';

class BannerDetailsPage extends StatelessWidget {
  const BannerDetailsPage({super.key, required this.banner});

  final BannerModel banner;

  Future<void> _openLink(BuildContext context) async {
    final url = banner.linkUrl.trim();
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryDeep,
        elevation: 0,
        title: Text('Offer details', style: YouvText.subtitle(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 1.9,
              child: banner.imageUrl.isNotEmpty
                  ? Image.network(
                      banner.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.tint,
                        child: const Icon(
                          Icons.image_outlined,
                          color: AppColors.subText,
                          size: 36,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.tint,
                      child: const Icon(
                        Icons.image_outlined,
                        color: AppColors.subText,
                        size: 36,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          if (banner.title.isNotEmpty)
            Text(
              banner.title,
              style: YouvText.display(context)?.copyWith(
                fontSize: 28,
                height: 1.15,
                color: AppColors.primaryDeep,
              ),
            ),
          if (banner.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              banner.description,
              style: YouvText.body(context)?.copyWith(
                color: AppColors.text,
                height: 1.55,
              ),
            ),
          ],
          if (banner.linkUrl.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: YouvSurfaces.card(radius: YouvRadii.l),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.link_rounded,
                    color: AppColors.primaryDeep,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      banner.linkUrl,
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (banner.linkUrl.isNotEmpty)
            YouvPrimaryButton(
              label: 'Open offer link',
              onTap: () => _openLink(context),
            ),
        ],
      ),
    );
  }
}
