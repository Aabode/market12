import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../localization/app_localization.dart';
import '../../services/image_service.dart';
import '../../theme/app_theme.dart';
import 'app_image.dart';
import 'custom_text.dart';

class MarketplaceCard extends StatelessWidget {
  final String? image;
  final String? imagePath;
  final String title;
  final String? price;
  final List<String> metadata;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const MarketplaceCard({
    super.key,
    required this.image,
    this.imagePath,
    required this.title,
    this.price,
    this.metadata = const <String>[],
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cardWidth = width ?? AppResponsive.cardWidth(context);
    final cardHeight = height ?? AppResponsive.cardHeight(context);
    final metadataText = metadata
        .map((item) => AppLocalization.translate(item, context))
        .join('  •  ');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: cardWidth,
      height: cardHeight,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MarketplaceCardImage(
                image: image,
                imagePath: imagePath,
                placeholder: Container(
                  color: scheme.primaryContainer,
                  child: Icon(
                    Icons.image_outlined,
                    size: 36,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  LimitedLinesText(
                    text: title,
                    maxLine: 2,
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  if (price != null) ...[
                    const SizedBox(height: 4),
                    TextWidget(
                      text: price,
                      color: scheme.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      metadataText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppLocalization.textStyle(
                        context,
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketplaceCardImage extends StatefulWidget {
  const _MarketplaceCardImage({
    required this.image,
    required this.imagePath,
    required this.placeholder,
  });

  final String? image;
  final String? imagePath;
  final Widget placeholder;

  @override
  State<_MarketplaceCardImage> createState() => _MarketplaceCardImageState();
}

class _MarketplaceCardImageState extends State<_MarketplaceCardImage> {
  Future<String>? _signedUrl;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant _MarketplaceCardImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath) _resolve();
  }

  void _resolve() {
    final path = widget.imagePath;
    if (widget.image == null &&
        path != null &&
        Get.isRegistered<ImageService>()) {
      _signedUrl = Get.find<ImageService>().getAdvertisementImageSignedUrl(path);
    } else {
      _signedUrl = null;
    }
  }

  Widget _render(String? url) {
    if (url == null || url.isEmpty) return widget.placeholder;
    return AppImage(
      url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.lg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final directUrl = widget.image;
    if (directUrl != null && directUrl.isNotEmpty) return _render(directUrl);
    final signedUrl = _signedUrl;
    if (signedUrl == null) return widget.placeholder;
    return FutureBuilder<String>(
      future: signedUrl,
      builder: (context, snapshot) {
        if (snapshot.hasError) return widget.placeholder;
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return _render(snapshot.data);
      },
    );
  }
}
