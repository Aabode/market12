// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import 'package:flutter_material_color_picker/flutter_material_color_picker.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';

class CreateAdAddDetailPickColorField extends StatefulWidget {
  final String hintText;

  const CreateAdAddDetailPickColorField({super.key, required this.hintText});

  @override
  State<CreateAdAddDetailPickColorField> createState() =>
      _CreateAdAddDetailPickColorFieldState();
}

class _CreateAdAddDetailPickColorFieldState
    extends State<CreateAdAddDetailPickColorField> {
  Color? selectedColor;

  void pickColor() {
    ColorSwatch? _tempMainColor;
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          contentPadding: const EdgeInsets.all(18.0),
          title: TextWidget(
            text: 'Pick Color',
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: AppFontSize.screenTitle,
            fontWeight: AppFontweight.semi_bold.font,
          ),
          content: MaterialColorPicker(
            alignment: WrapAlignment.center,
            shrinkWrap: true,
            circleSize: ResponsiveSize.h * 35,
            colors: fullMaterialColors,
            selectedColor: selectedColor,
            onMainColorChange: (color) =>
                setState(() => _tempMainColor = color),
          ),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: TextWidget(
                text: 'Cancel',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.buttonText,
                fontWeight: AppFontweight.medium.font,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() => selectedColor = _tempMainColor);
              },
              child: TextWidget(
                text: 'Submit',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.buttonText,
                fontWeight: AppFontweight.medium.font,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: pickColor,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveSize.w * 10,
          vertical: ResponsiveSize.h * 16,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant, width: 1),
        ),
        child: Row(
          children: [
            Image.asset(
              AppAssets.bodyColor,
              color: Theme.of(context).colorScheme.primary,
              height: ResponsiveSize.h * 22,
            ),
            12.width,
            Expanded(
              child: selectedColor == null
                  ? Row(
                      children: [
                        TextWidget(
                          text: widget.hintText,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: AppFontSize.textFieldFontSize,
                          fontWeight: AppFontweight.medium.font,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          height: ResponsiveSize.h * 19,
                          width: ResponsiveSize.w * 19,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selectedColor,
                          ),
                        ),
                      ],
                    ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              color: Theme.of(context).colorScheme.onSurface,
              size: ResponsiveSize.h * 25,
            ),
          ],
        ),
      ),
    );
  }
}
