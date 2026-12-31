import 'package:classified_marketplace_demo/utils/app_font_weights.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_colors.dart';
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
  // double contentVerticlePadding = 19,
  double height = 59,
  String? Function(String?)? onValidator,
  // bool validator = false,
  TextInputType? keyboardType,
  int maxline = 1,
  Color fillColor = Colors.transparent,
  double borderWidth = 1,
  Color borderColor = AppColors.textFieldBorderColor,
  double borderRadius = 12,
  Color hintTextColor = AppColors.textFieldhintColor,
  bool enabled = true,
}) {
  return TextFormField(
    onTap: ontap,
    enabled: enabled,
    validator: onValidator,
    onChanged: (v) {
      onChangedbool ? onChanged!(v) : (v) {};
    },
    maxLines: maxline,
    keyboardType: keyboardType,
    style: GoogleFonts.baloo2(
      color: AppColors.titleColor,
      fontSize: AppFontSize.textFieldFontSize,
      fontWeight: AppFontweight.medium.font,
    ),
    controller: controller,
    textAlign: TextAlign.start,
    obscureText: isobscure!,
    decoration: InputDecoration(
      contentPadding: EdgeInsets.symmetric(
        horizontal: ResponsiveSize.w * 16,
        vertical: ResponsiveSize.h * 17,
      ),
      hintStyle: GoogleFonts.baloo2(
        fontSize: AppFontSize.textFieldFontSize,
        color: hintTextColor,
        fontWeight: AppFontweight.medium.font,
      ),
      hintText: hint,
      fillColor: fillColor,
      filled: true,
      prefixIcon: prefixWidget,
      suffixIcon: suffixWidget,
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor, width: borderWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor, width: borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor, width: borderWidth),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(color: Colors.transparent, width: 0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(color: Colors.transparent, width: 0),
      ),
      errorStyle: GoogleFonts.baloo2(
        color: Colors.red,
        fontSize: AppFontSize.extraSmalldiscription,
        fontWeight: AppFontweight.normal.font,
      ),
    ),
  );
}
