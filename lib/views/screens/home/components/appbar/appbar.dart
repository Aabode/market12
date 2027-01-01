import 'package:classified_marketplace_demo/controllers/location_controller.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/utils/app_market.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 96,
      color: scheme.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppResponsive.pagePadding(context),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: AppLocalization.translate('Menu', context),
                onPressed: () => Get.toNamed(AppRouteNames.categories),
                icon: Icon(Icons.menu_rounded, color: scheme.onSurface),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      text: 'Welcome home',
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    InkWell(
                      onTap: () => Get.toNamed(AppRouteNames.location),
                      borderRadius: BorderRadius.circular(4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Obx(() {
                              final controller =
                                  Get.isRegistered<LocationController>()
                                      ? Get.find<LocationController>()
                                      : null;
                              final province = controller?.selectedProvince.value;
                              final city = controller?.selectedCity.value;
                              final languageCode = Localizations
                                      .maybeLocaleOf(context)
                                      ?.languageCode ??
                                  'en';
                              final location = province == null
                                  ? AppMarket.defaultLocation
                                  : city == null
                                      ? province.nameFor(languageCode)
                                      : '${city.nameFor(languageCode)}, ${province.nameFor(languageCode)}';
                              return LimitedLinesText(
                                text: location,
                                maxLine: 1,
                                color: scheme.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              );
                            }),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppLocalization.translate('Notifications', context),
                onPressed: () => Get.toNamed(AppRouteNames.notifications),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
