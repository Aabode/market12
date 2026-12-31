import 'package:flutter/material.dart';

import '../../../../../../utils/app_colors.dart';
import '../../../../../../utils/app_font_sizes.dart';
import '../../../../../../utils/app_font_weights.dart';
import '../../../../../../utils/responsive_sizes.dart';
import '../../../../../widgets/custom_checkbox.dart';
import '../../../../../widgets/custom_text.dart';

class CreateAdAddPropertyDetailAdditionalInfo extends StatefulWidget {
  const CreateAdAddPropertyDetailAdditionalInfo({super.key});

  @override
  State<CreateAdAddPropertyDetailAdditionalInfo> createState() =>
      _CreateAdAddPropertyDetailAdditionalInfoState();
}

class _CreateAdAddPropertyDetailAdditionalInfoState
    extends State<CreateAdAddPropertyDetailAdditionalInfo> {
  List<String> additionalInfo = [
    'Maids Room',
    'Study',
    'Waste Disposal',
    'Shared Kitchen',
    'Security',
    'Maid Service',
    'Central A/C % Heating',
    'Concierge Service',
    'Shared Spa',
    'Shared Gym',
    'Prayer Room',
    'Laundry Room',
    'Balcony',
    'Private Garden',
    'Private Pool',
    'Private Gym',
    'Private Jacuzzi',
    'Shared Pool',
    'Covered Parking',
    'View Of Water Service',
    'Kids Play Area',
    'Storage Areas',
    'Maintenance Staff',
    'ATM Facility',
  ];
  List<bool> selectedadditionalInfo = List.generate(24, (index) => false);
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      clipBehavior: Clip.none,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: ResponsiveSize.h * 40,
          mainAxisSpacing: ResponsiveSize.w * 0,
          crossAxisSpacing: ResponsiveSize.w * 10),
      itemCount: additionalInfo.length,
      itemBuilder: (BuildContext context, int index) {
        return Row(
          children: [
            CustomCheckBox(
                checkBoxColor: AppColors.primaryColor,
                onPressed: () {
                  setState(() {
                    selectedadditionalInfo[index] =
                        !selectedadditionalInfo[index];
                  });
                },
                value: selectedadditionalInfo[index] == true ? true : false),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedadditionalInfo[index] =
                        !selectedadditionalInfo[index];
                  });
                },
                child: TextWidget(
                    color: AppColors.subtitleColor,
                    fontSize: AppFontSize.discription,
                    fontWeight: AppFontweight.normal.font,
                    text: additionalInfo[index]),
              ),
            )
          ],
        );
      },
    );
  }
}
