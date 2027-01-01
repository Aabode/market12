import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_font_weights.dart';
import '../../utils/responsive_sizes.dart';
import 'custom_text.dart';

// ignore: must_be_immutable
class CustomButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double borderRadius;
  final double height;
  final double width;
  final Color buttonColor;
  final String centerContent;
  final double borderwidth;
  final Color borderColor;
  final Color textColor;
  final double fontSize;
  final Widget icon;

  const CustomButton({
    super.key,
    this.onPressed,
    this.borderRadius = 8,
    this.height = 50,
    this.width = double.infinity,
    this.buttonColor = AppColors.primaryColor,
    required this.centerContent,
    this.borderwidth = 0,
    this.borderColor = Colors.transparent,
    this.textColor = AppColors.buttonTextColor,
    this.fontSize = 16,
    this.icon = const SizedBox(),
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPrimary =
        buttonColor == AppColors.primaryColor || buttonColor == scheme.primary;
    final resolvedButtonColor = onPressed == null
        ? scheme.onSurface.withOpacity(0.12)
        : isPrimary
            ? scheme.primary
            : buttonColor == AppColors.redColor
                ? scheme.error
                : buttonColor;
    final resolvedBorderColor = borderColor == AppColors.textFieldBorderColor
        ? scheme.outlineVariant
        : borderColor;
    final resolvedTextColor = onPressed == null
        ? scheme.onSurface.withOpacity(0.38)
        : isPrimary &&
                (textColor == AppColors.buttonTextColor ||
                    textColor == AppColors.whiteTextColor)
            ? scheme.onPrimary
            : textColor;

    return MaterialButton(
      clipBehavior: Clip.none,
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      height: ResponsiveSize.h * height,
      minWidth: width,
      elevation: 0,
      color: resolvedButtonColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Container(
        height: ResponsiveSize.h * height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: resolvedButtonColor,
          border: Border.all(color: resolvedBorderColor, width: borderwidth),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              TextWidget(
                fontSize: ResponsiveSize.setSp(fontSize),
                fontWeight: AppFontweight.semi_bold.font,
                text: centerContent,
                color: resolvedTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
