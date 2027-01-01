import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_text.dart';

class CreateAdAddDetailDropDownButton extends StatefulWidget {
  final String hintText;
  final List<String> items;
  final String prefixIcon;

  const CreateAdAddDetailDropDownButton({
    super.key,
    required this.items,
    this.hintText = '',
    required this.prefixIcon,
  });

  @override
  State<CreateAdAddDetailDropDownButton> createState() =>
      _CreateAdAddDetailDropDownButtonState();
}

class _CreateAdAddDetailDropDownButtonState
    extends State<CreateAdAddDetailDropDownButton> {
  String? selectedItem;
  @override
  Widget build(BuildContext context) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Image.asset(
            widget.prefixIcon,
            color: Theme.of(context).colorScheme.primary,
            height: ResponsiveSize.h * 22,
          ),
          12.width,
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                dropdownColor: Theme.of(context).colorScheme.surface,
                isExpanded: true,
                value: selectedItem,
                alignment: Alignment.center,
                isDense: true,
                menuMaxHeight: MediaQuery.of(context).size.height * 0.6,
                icon: Icon(
                  Icons.arrow_drop_down_rounded,
                  color: Theme.of(context).colorScheme.onSurface,
                  size: ResponsiveSize.h * 25,
                ),
                style: AppLocalization.textStyle(
                  context,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: AppFontSize.textFieldFontSize,
                  fontWeight: AppFontweight.medium.font,
                ),
                hint: Row(
                  children: [
                    TextWidget(
                      text: widget.hintText,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: AppFontSize.textFieldFontSize,
                      fontWeight: AppFontweight.medium.font,
                    ),
                  ],
                ),
                onChanged: (String? value) {
                  setState(() {
                    selectedItem = value!;
                  });
                },
                items: widget.items.map((String model) {
                  return DropdownMenuItem<String>(
                    value: model,
                    child: Text(
                      AppLocalization.translate(model, context),
                      style: AppLocalization.textStyle(
                        context,
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: AppFontSize.textFieldFontSize,
                        fontWeight: AppFontweight.medium.font,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
