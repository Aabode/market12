import 'package:classified_marketplace_demo/controllers/theme_controller.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_appbar.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  static const List<ThemeMode> modes = <ThemeMode>[
    ThemeMode.system,
    ThemeMode.light,
    ThemeMode.dark,
  ];

  String _label(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System theme';
      case ThemeMode.light:
        return 'Light theme';
      case ThemeMode.dark:
        return 'Dark theme';
      default:
        return 'System theme';
    }
  }

  IconData _icon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.phone_iphone_outlined;
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      default:
        return Icons.phone_iphone_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : Get.put(ThemeController());

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Appearance'),
      ),
      body: Obx(() {
        final scheme = Theme.of(context).colorScheme;
        final selectedMode = controller.themeMode.value;
        return ListView(
          padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
          children: [
            TextWidget(
              text: 'Appearance',
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 20),
            ...modes.map((mode) {
              final isSelected = selectedMode == mode;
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
                      _icon(mode),
                      color: isSelected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    title: TextWidget(
                      text: _label(mode),
                      color: scheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                        : null,
                    onTap: () => controller.setThemeMode(mode),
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
