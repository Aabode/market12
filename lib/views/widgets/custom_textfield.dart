import 'package:classified_marketplace_demo/utils/app_font_weights.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_font_sizes.dart';
import '../../utils/responsive_sizes.dart';

Widget customTextfield({
  TextEditingController? controller,
  VoidCallback? ontap,
  String? hint,
  bool? isobscure = false,
  Widget? prefixWidget,
  Widget? suffixWidget,
  Function? onFieldSubmitted,
  Function? onChanged,
  bool onChangedbool = false,
  double height = 59,
  String? Function(String?)? onValidator,
  TextInputType? keyboardType,
  int maxline = 1,
  Color fillColor = AppColors.textFieldFillColor,
  double borderWidth = 1,
  Color borderColor = AppColors.textFieldBorderColor,
  double borderRadius = 12,
  Color hintTextColor = AppColors.textFieldhintColor,
  bool enabled = true,
}) {
  return Builder(
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      final resolvedFillColor = fillColor == AppColors.textFieldFillColor
          ? scheme.surface
          : fillColor;
      final resolvedBorderColor = borderColor == AppColors.textFieldBorderColor
          ? scheme.outlineVariant
          : borderColor;
      final border = OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: resolvedBorderColor,
          width: borderWidth,
        ),
      );

      return TextFormField(
        onTap: ontap,
        enabled: enabled,
        validator: (value) {
          final error = onValidator?.call(value);
          return error == null
              ? null
              : AppLocalization.translate(error, context);
        },
        onChanged: (value) {
          if (onChangedbool || onChanged != null) onChanged?.call(value);
        },
        onFieldSubmitted: (value) => onFieldSubmitted?.call(value),
        maxLines: maxline,
        keyboardType: keyboardType,
        style: AppLocalization.textStyle(
          context,
          color: scheme.onSurface,
          fontSize: AppFontSize.textFieldFontSize,
          fontWeight: AppFontweight.medium.font,
        ),
        controller: controller,
        textAlign: TextAlign.start,
        obscureText: isobscure ?? false,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            horizontal: ResponsiveSize.w * 16,
            vertical: ResponsiveSize.h * 17,
          ),
          hintStyle: AppLocalization.textStyle(
            context,
            fontSize: AppFontSize.textFieldFontSize,
            color: hintTextColor,
            fontWeight: AppFontweight.medium.font,
          ),
          hintText: AppLocalization.translate(hint, context),
          fillColor: resolvedFillColor,
          filled: true,
          prefixIcon: prefixWidget,
          suffixIcon: suffixWidget,
          disabledBorder: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: scheme.primary, width: borderWidth),
          ),
          errorBorder: border,
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: scheme.error, width: borderWidth),
          ),
          errorStyle: AppLocalization.textStyle(
            context,
            color: scheme.error,
            fontSize: AppFontSize.extraSmalldiscription,
            fontWeight: AppFontweight.normal.font,
          ),
        ),
      );
    },
  );
}
