import 'package:flutter/material.dart';
import 'app_image.dart';
import 'custom_text.dart';

class CategoryChip extends StatelessWidget {
  final String image;
  final String title;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.image,
    required this.title,
    this.icon,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      width: 72,
      height: 88,
      decoration: BoxDecoration(
        color: selected ? scheme.primary : scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon != null
                  ? Icon(
                      icon!,
                      size: 34,
                      color: selected ? scheme.onPrimary : scheme.primary,
                    )
                  : AppImage(
                      image,
                      width: 34,
                      height: 34,
                      fit: BoxFit.contain,
                      color: selected ? scheme.onPrimary : null,
                    ),
              const SizedBox(height: 6),
              LimitedLinesText(
                text: title,
                maxLine: 1,
                textAlign: TextAlign.center,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
