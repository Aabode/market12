import 'package:classified_marketplace_demo/utils/app_font_sizes.dart';
import 'package:classified_marketplace_demo/utils/app_font_weights.dart';
import 'package:classified_marketplace_demo/utils/app_market.dart';
import 'package:flutter/material.dart';
import 'custom_text.dart';

/// Afghanistan is the only market supported by Afghan Bazar, so the phone
/// picker intentionally does not offer unrelated country codes.
class PhoneNumberPicker extends StatelessWidget {
  final Function(String) onCountryCodeSelected;

  const PhoneNumberPicker({super.key, required this.onCountryCodeSelected});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: scheme.surface,
      title: TextWidget(
        text: 'Select Country',
        fontSize: AppFontSize.title,
        fontWeight: AppFontweight.medium.font,
        color: scheme.onSurface,
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width < 360 ? 220 : 280,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Text('🇦🇫', style: TextStyle(fontSize: 30)),
          title: TextWidget(
            text: AppMarket.countryName,
            fontSize: AppFontSize.title,
            fontWeight: AppFontweight.medium.font,
            color: scheme.onSurface,
          ),
          subtitle: TextWidget(
            text: AppMarket.callingCode,
            fontSize: AppFontSize.discription,
            fontWeight: AppFontweight.normal.font,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () {
            onCountryCodeSelected(AppMarket.callingCode);
            Navigator.of(context).pop();
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: TextWidget(
            text: 'Cancel',
            color: scheme.primary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
