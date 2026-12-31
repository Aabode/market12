import 'package:classified_marketplace_demo/views/widgets/custom_textfield.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/app_images.dart';
import '../../../../utils/responsive_sizes.dart';
import '../../../widgets/custom_text.dart';
import '../../../widgets/phone_number_picker.dart';

// ignore: must_be_immutable
class ProfileUserInfo extends StatefulWidget {
  bool isEditProfile;
  ProfileUserInfo({super.key, this.isEditProfile = false});

  @override
  State<ProfileUserInfo> createState() => _ProfileUserInfoState();
}

class _ProfileUserInfoState extends State<ProfileUserInfo> {
  String selectedCountryCode = '+92';

  void updateCountryCode(String newCode) {
    setState(() {
      selectedCountryCode = newCode;
    });
  }

  bool showPassword = true;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Name',
          controller: TextEditingController(text: 'Esther Howard'),
          prefixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              AppAssets.profileIcon,
              color: AppColors.primaryColor,
              height: ResponsiveSize.h * 22,
            ),
          ),
        ),
        20.height,
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Email Address',
          controller: TextEditingController(text: 'estherhoward@gmail.com'),
          prefixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              AppAssets.email,
              color: AppColors.primaryColor,
              height: ResponsiveSize.h * 22,
            ),
          ),
        ),
        20.height,
        customTextfield(
          enabled: widget.isEditProfile,
          hint: 'Password',
          isobscure: showPassword,
          controller: TextEditingController(text: 'esther123'),
          prefixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(
              AppAssets.lock,
              color: AppColors.primaryColor,
              height: ResponsiveSize.h * 22,
            ),
          ),
          suffixWidget: Padding(
            padding: const EdgeInsets.all(12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  showPassword = !showPassword;
                });
              },
              child: Icon(
                showPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textFieldhintColor,
                size: ResponsiveSize.h * 22,
              ),
            ),
          ),
        ),
        20.height,
        customTextfield(
          enabled: widget.isEditProfile,
          hint: '000 000 0000',
          keyboardType: TextInputType.number,
          controller: TextEditingController(text: '3234590922'),
          prefixWidget: InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  return PhoneNumberPicker(
                    onCountryCodeSelected: updateCountryCode,
                  );
                },
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(
                left: 5,
                top: 7,
                bottom: 7,
                right: 5,
              ),
              child: SizedBox(
                width: selectedCountryCode.length > 3
                    ? ResponsiveSize.w * 80
                    : ResponsiveSize.w * 75,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      AppAssets.phoneNumber,
                      color: AppColors.primaryColor,
                      height: ResponsiveSize.h * 22,
                    ),
                    selectedCountryCode.length > 3 ? 0.width : 5.width,
                    TextWidget(
                      color: AppColors.subtitleColor,
                      fontSize: AppFontSize.extraSmalldiscription,
                      fontWeight: AppFontweight.medium.font,
                      text: selectedCountryCode,
                    ),
                    SizedBox(
                      height: ResponsiveSize.h * 30,
                      child: const VerticalDivider(
                        color: AppColors.textFieldBorderColor,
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
