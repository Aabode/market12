import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';
import '../../utils/responsive_sizes.dart';

// ignore: must_be_immutable
class CustomCheckBox extends StatelessWidget {
  final VoidCallback onPressed;
  bool value;
  final double size;
  final Color checkBoxColor;
  final Color borderColor;
  CustomCheckBox(
      {super.key,
      required this.onPressed,
      required this.value,
      this.size = 18,
      this.checkBoxColor = AppColors.redColor,
      this.borderColor = AppColors.subtitleColor});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Container(
          height: ResponsiveSize.h * size,
          width: ResponsiveSize.w * size,
          decoration: BoxDecoration(
              color:
                  value ? checkBoxColor.withOpacity(0.8) : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                  color: value ? Colors.transparent : borderColor,
                  width: value ? 0 : 1)),
          child: value
              ? Center(
                  child: Icon(
                  Icons.done_rounded,
                  color: Colors.white,
                  size: ResponsiveSize.h * size - 5,
                ))
              : const SizedBox()),
    );
  }
}
