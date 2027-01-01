import 'package:classified_marketplace_demo/utils/app_market.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_textfield.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/app_images.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/phone_number_picker.dart';

class ProfileUserInfo extends StatefulWidget {
  final bool isEditProfile;

  const ProfileUserInfo({super.key, this.isEditProfile = false});

  @override
  State<ProfileUserInfo> createState() => _ProfileUserInfoState();
}

class _ProfileUserInfoState extends State<ProfileUserInfo> {
  String selectedCountryCode = AppMarket.callingCode;

  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController emailController = TextEditingController();
  late final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void updateCountryCode(String newCode) {
    setState(() => selectedCountryCode = newCode);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Name',
          controller: nameController,
          prefixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              AppAssets.profileIcon,
              color: scheme.primary,
              height: ResponsiveSize.h * 22,
            ),
          ),
        ),
        20.height,
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Email Address',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          prefixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              AppAssets.email,
              color: scheme.primary,
              height: ResponsiveSize.h * 22,
            ),
          ),
        ),
        20.height,
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Phone',
          keyboardType: TextInputType.phone,
          controller: phoneController,
          prefixWidget: InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => PhoneNumberPicker(
                onCountryCodeSelected: updateCountryCode,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: SizedBox(
                width: selectedCountryCode.length > 3
                    ? ResponsiveSize.w * 80
                    : ResponsiveSize.w * 75,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppAssets.phoneNumber,
                      color: scheme.primary,
                      height: ResponsiveSize.h * 22,
                    ),
                    selectedCountryCode.length > 3 ? 0.width : 5.width,
                    TextWidget(
                      color: scheme.onSurfaceVariant,
                      fontSize: AppFontSize.extraSmalldiscription,
                      fontWeight: AppFontweight.medium.font,
                      text: selectedCountryCode,
                    ),
                    SizedBox(
                      height: ResponsiveSize.h * 30,
                      child: VerticalDivider(
                        color: scheme.outlineVariant,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        20.height,
      ],
    );
  }
}
