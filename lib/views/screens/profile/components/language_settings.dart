import 'package:classified_marketplace_demo/controllers/locale_controller.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_appbar.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  static const List<List<String>> languages = <List<String>>[
    <String>['fa', 'Dari', 'دری'],
    <String>['ps', 'Pashto', 'پښتو'],
    <String>['en', 'English', 'English'],
  ];

  @override
  Widget build(BuildContext context) {
    final localeController = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController());

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Language'),
      ),
      body: Obx(() {
        final scheme = Theme.of(context).colorScheme;
        final selectedCode = localeController.locale.value.languageCode;
        return ListView(
          padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
          children: [
            TextWidget(
              text: 'Select Language',
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 20),
            ...languages.map((language) {
              final code = language[0];
              final isSelected = code == selectedCode;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.primary.withOpacity(0.08)
                        : scheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSelected ? scheme.primary : scheme.outlineVariant,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.language_rounded,
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    title: TextWidget(
                      text: language[1],
                      color: scheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    subtitle: TextWidget(
                      text: language[2],
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                        : null,
                    onTap: () => localeController.changeLanguage(code),
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
