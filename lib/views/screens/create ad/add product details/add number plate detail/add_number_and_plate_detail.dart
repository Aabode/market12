// ignore_for_file: deprecated_member_use

import 'package:classified_marketplace_demo/views/screens/bottom%20navigation%20bar/bottom_navbar.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../utils/app_colors.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_appbar.dart';
import '../../../../widgets/custom_btn.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_textfield.dart';
import '../../../../widgets/navigation_transitions.dart';
import '../../../../widgets/phone_number_picker.dart';
import '../components/add_product_image.dart';

class CreateAdAddNumberAndPlateDetail extends StatefulWidget {
  const CreateAdAddNumberAndPlateDetail({super.key});

  @override
  State<CreateAdAddNumberAndPlateDetail> createState() =>
      _CreateAdAddNumberAndPlateDetailState();
}

class _CreateAdAddNumberAndPlateDetailState
    extends State<CreateAdAddNumberAndPlateDetail> {
  late PageController _pageController;
  String selectedCountryCode = '+92';

  void updateCountryCode(String newCode) {
    setState(() {
      selectedCountryCode = newCode;
    });
  }

  bool allowWhatsAppContact = false;

  final List<String> productCondition = ['New', 'Old'];
  int selectedPlateDesign = 0;
  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: selectedPlateDesign);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void onPageChanged(int page) {
    setState(() {
      selectedPlateDesign = page;
    });
  }

  void onTap(int tab) {
    setState(() {
      selectedPlateDesign = tab;
      _pageController.animateToPage(
        tab,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Place an Ad'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              10.height,
              TextWidget(
                textAlign: TextAlign.start,
                text: 'Tell us about your Number Plate',
                color: AppColors.titleColor,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              15.height,
              const CreateAdAddProductImage(),
              20.height,
              customTextfield(
                hint: 'Title',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.textIcon,
                    color: AppColors.primaryColor,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Plate Code',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.plateCode,
                    color: AppColors.primaryColor,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Plate Number',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.plateCode,
                    color: AppColors.primaryColor,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              Container(
                height: ResponsiveSize.h * 55,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.textFieldFillColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          fontSize: AppFontSize.discription,
                          textColor: selectedPlateDesign == 0
                              ? AppColors.whiteTextColor
                              : AppColors.textFieldhintColor,
                          buttonColor: selectedPlateDesign == 0
                              ? AppColors.primaryColor
                              : Colors.transparent,
                          centerContent: 'Classic Design',
                          onPressed: () {
                            onTap(0);
                          },
                        ),
                      ),
                      Expanded(
                        child: CustomButton(
                          fontSize: AppFontSize.discription,
                          textColor: selectedPlateDesign == 1
                              ? AppColors.whiteTextColor
                              : AppColors.textFieldhintColor,
                          buttonColor: selectedPlateDesign == 1
                              ? AppColors.primaryColor
                              : Colors.transparent,
                          centerContent: 'New Design',
                          onPressed: () {
                            onTap(1);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              20.height,
              SizedBox(
                height: ResponsiveSize.h * 160,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: onPageChanged,
                  children: [
                    Container(
                      height: ResponsiveSize.h * 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textFieldBorderColor,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          AppAssets.plateDesign,
                          height: ResponsiveSize.h * 100,
                        ),
                      ),
                    ),
                    Container(
                      height: ResponsiveSize.h * 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textFieldBorderColor,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          AppAssets.plateDesign,
                          height: ResponsiveSize.h * 100,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Price',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.locationIcon,
                    color: AppColors.primaryColor,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              SizedBox(
                height: ResponsiveSize.h * 188,
                child: customTextfield(
                  maxline: 17,
                  hint: 'Description',
                  prefixWidget: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        3.height,
                        Image.asset(
                          AppAssets.email,
                          color: AppColors.primaryColor,
                          height: ResponsiveSize.h * 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              20.height,
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  AppAssets.location,
                  height: ResponsiveSize.h * 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              20.height,
              TextWidget(
                text: 'Contact Information',
                color: AppColors.titleColor,
                fontSize: AppFontSize.sectiontitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              20.height,
              customTextfield(
                hint: 'Name',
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
                hint: 'Phone Number',
                keyboardType: TextInputType.number,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Container(
                        height: ResponsiveSize.h * 35,
                        width: ResponsiveSize.w * 35,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5.8),
                          color: const Color(0xff25F073).withOpacity(0.2),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Image.asset(AppAssets.whatsapp),
                          ),
                        ),
                      ),
                      10.width,
                      TextWidget(
                        color: AppColors.titleColor,
                        fontSize: AppFontSize.discription,
                        fontWeight: AppFontweight.normal.font,
                        text: 'Allow WhatsApp contact ',
                      ),
                    ],
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      inactiveThumbColor: Colors.grey[400],
                      value: allowWhatsAppContact,
                      onChanged: (value) {
                        setState(() {
                          allowWhatsAppContact = value;
                        });
                      },
                      activeColor: AppColors.primaryColor,
                      activeTrackColor: Colors.grey[200],
                      inactiveTrackColor: Colors.grey[200],
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      overlayColor: MaterialStatePropertyAll(Colors.grey[300]),
                      trackOutlineColor: const MaterialStatePropertyAll(
                        Colors.transparent,
                      ),
                    ),
                  ),
                ],
              ),
              25.height,
              CustomButton(
                centerContent: 'Post Your Add',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    BottomToTopTransition(const BottomNavBar()),
                  );
                },
              ),
              25.height,
            ],
          ),
        ),
      ),
    );
  }
}
