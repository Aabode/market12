import 'package:flutter/material.dart';
import 'custom_text.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onShowAll;
  final String showAllLabel;

  const SectionHeader({
    super.key,
    required this.title,
    this.onShowAll,
    this.showAllLabel = 'Show all',
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Row(
      children: [
        Expanded(
          child: TextWidget(
            text: title,
            color: scheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (onShowAll != null)
          TextButton(
            onPressed: onShowAll,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextWidget(
                  text: showAllLabel,
                  color: scheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                const SizedBox(width: 4),
                Icon(
                  isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                  size: 16,
                  color: scheme.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
