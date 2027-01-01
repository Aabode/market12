import 'package:classified_marketplace_demo/controllers/location_controller.dart';
import 'package:classified_marketplace_demo/models/location_models.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_btn.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/app_font_sizes.dart';
import '../../../utils/app_font_weights.dart';
import '../../../utils/responsive_sizes.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/sizedbox_extention.dart';

/// Province/city selection for the Afghan location system.
///
/// The city list is supplied by Supabase only after an administrator verifies
/// it. The offline province reference does not contain city records.
class SetLocation extends StatelessWidget {
  const SetLocation({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LocationController>()
        ? Get.find<LocationController>()
        : Get.put(LocationController());

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Location'),
      ),
      body: Obx(() {
        final languageCode =
            Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
        final selectedProvince = controller.selectedProvince.value;
        final selectedCity = controller.selectedCity.value;
        final visibleCities = controller.cities.value;

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                10.height,
                TextWidget(
                  text: 'Select your province and city',
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: AppFontSize.sectiontitle,
                  fontWeight: AppFontweight.semi_bold.font,
                ),
                if (controller.isLoading.value) ...[
                  10.height,
                  const LinearProgressIndicator(),
                ],
                20.height,
                _provinceField(
                  context,
                  controller,
                  languageCode,
                  selectedProvince,
                ),
                20.height,
                _cityField(
                  context,
                  controller,
                  languageCode,
                  selectedCity,
                  visibleCities,
                ),
                if (selectedProvince == null) ...[
                  10.height,
                  TextWidget(
                    text: 'Select a province first',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: AppFontSize.discription,
                    fontWeight: AppFontweight.normal.font,
                  ),
                ] else if (visibleCities.isEmpty) ...[
                  10.height,
                  TextWidget(
                    text: 'No verified cities available yet',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: AppFontSize.discription,
                    fontWeight: AppFontweight.normal.font,
                  ),
                  5.height,
                  TextWidget(
                    text:
                        'Cities will be added by administrators after verification',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: AppFontSize.extraSmalldiscription,
                    fontWeight: AppFontweight.normal.font,
                  ),
                ],
                30.height,
                CustomButton(
                  centerContent: 'Save location',
                  onPressed:
                      selectedProvince == null || controller.isSaving.value
                          ? null
                          : () async {
                              await controller.saveLocation();
                              if (context.mounted) Get.back();
                            },
                ),
                30.height,
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _provinceField(
    BuildContext context,
    LocationController controller,
    String languageCode,
    Province? selectedProvince,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: selectedProvince?.id,
      decoration: InputDecoration(
        labelText: AppLocalization.translate('Province', context),
        border: const OutlineInputBorder(),
      ),
      hint: TextWidget(
        text: 'Select province',
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: AppFontSize.title,
        fontWeight: AppFontweight.normal.font,
      ),
      items: controller.provinces.value
          .map(
            (province) => DropdownMenuItem<String>(
              value: province.id,
              child: TextWidget(
                text: province.nameFor(languageCode),
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.title,
                fontWeight: AppFontweight.medium.font,
              ),
            ),
          )
          .toList(),
      onChanged: (id) {
        if (id == null) return;
        for (final province in controller.provinces.value) {
          if (province.id == id) {
            controller.selectProvince(province);
            break;
          }
        }
      },
    );
  }

  Widget _cityField(
    BuildContext context,
    LocationController controller,
    String languageCode,
    City? selectedCity,
    List<City> visibleCities,
  ) {
    final selectableCities =
        visibleCities.where((city) => city.id != null).toList();
    return DropdownButtonFormField<String>(
      initialValue: selectedCity?.id?.toString(),
      decoration: InputDecoration(
        labelText: AppLocalization.translate('City', context),
        border: const OutlineInputBorder(),
      ),
      hint: TextWidget(
        text: 'Select city',
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: AppFontSize.title,
        fontWeight: AppFontweight.normal.font,
      ),
      items: selectableCities
          .map(
            (city) => DropdownMenuItem<String>(
              value: city.id!.toString(),
              child: TextWidget(
                text: city.nameFor(languageCode),
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.title,
                fontWeight: AppFontweight.medium.font,
              ),
            ),
          )
          .toList(),
      onChanged: selectableCities.isEmpty
          ? null
          : (id) {
              if (id == null) return;
              for (final city in selectableCities) {
                if (city.id?.toString() == id) {
                  controller.selectCity(city);
                  break;
                }
              }
            },
    );
  }
}
