import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/responsive_sizes.dart';

// ignore: must_be_immutable
class CustomCheckBox extends StatelessWidget {
  final VoidCallback onPressed;
  bool value;
  final double size;
  final Color checkBoxColor;
  final Color borderColor;

  CustomCheckBox({
    super.key,
    required this.onPressed,
    required this.value,
    this.size = 18,
    this.checkBoxColor = AppColors.redColor,
    this.borderColor = AppColors.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final resolvedCheckColor = checkBoxColor == AppColors.primaryColor
        ? scheme.primary
        : checkBoxColor == AppColors.redColor
            ? scheme.error
            : checkBoxColor;
    final resolvedBorderColor = borderColor == AppColors.subtitleColor
        ? scheme.onSurfaceVariant
        : borderColor == AppColors.textFieldBorderColor
            ? scheme.outlineVariant
            : borderColor;
    final resolvedCheckForeground = resolvedCheckColor == scheme.primary
        ? scheme.onPrimary
        : scheme.onError;
    final resolvedSize = ResponsiveSize.h * size;

    return IconButton(
      onPressed: onPressed,
      icon: Container(
        height: resolvedSize,
        width: ResponsiveSize.w * size,
        decoration: BoxDecoration(
          color: value ? resolvedCheckColor : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: value ? Colors.transparent : resolvedBorderColor,
            width: value ? 0 : 1,
          ),
        ),
        child: value
            ? Center(
                child: Icon(
                  Icons.done_rounded,
                  color: resolvedCheckForeground,
                  size: resolvedSize - 5,
                ),
              )
            : const SizedBox(),
      ),
    );
  }
}
