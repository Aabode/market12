import 'package:flutter/material.dart';

/// A small image wrapper with consistent cropping and graceful fallbacks.
/// It supports bundled assets and HTTPS images without adding a dependency.
class AppImage extends StatelessWidget {
  final String src;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? color;
  final String? semanticLabel;

  const AppImage(
    this.src, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.color,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      color: scheme.surface,
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
    final errorView = Container(
      color: scheme.surface,
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
      ),
    );

    if (src.isEmpty) {
      return ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: SizedBox(width: width, height: height, child: errorView),
      );
    }

    final isNetwork = src.startsWith('https://') || src.startsWith('http://');
    final image = isNetwork
        ? Image.network(
            src,
            width: width,
            height: height,
            fit: fit,
            color: color,
            semanticLabel: semanticLabel,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : placeholder,
            errorBuilder: (context, error, stackTrace) => errorView,
          )
        : Image.asset(
            src,
            width: width,
            height: height,
            fit: fit,
            color: color,
            semanticLabel: semanticLabel,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) return child;
              return placeholder;
            },
            errorBuilder: (context, error, stackTrace) => errorView,
          );

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Container(
        width: width,
        height: height,
        color: scheme.surface,
        child: image,
      ),
    );
  }
}
