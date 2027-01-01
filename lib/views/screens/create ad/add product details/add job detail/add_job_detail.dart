// ignore_for_file: deprecated_member_use

import 'package:classified_marketplace_demo/utils/app_market.dart';
import 'package:classified_marketplace_demo/views/screens/bottom%20navigation%20bar/bottom_navbar.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../utils/app_font_sizes.dart';
import '../../../../../utils/app_font_weights.dart';
import '../../../../../utils/app_images.dart';
import '../../../../../utils/responsive_sizes.dart';
import '../../../../widgets/custom_appbar.dart';
import '../../../../widgets/custom_btn.dart';
import '../../../../widgets/custom_checkbox.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_textfield.dart';
import '../../../../widgets/navigation_transitions.dart';
import '../../../../widgets/phone_number_picker.dart';
import '../components/add_product_image.dart';
import '../components/dropdown.dart';
import 'components/select_benefits.dart';
import 'components/select_languages.dart';

class CreateAdAddJobDetail extends StatefulWidget {
  const CreateAdAddJobDetail({super.key});

  @override
  State<CreateAdAddJobDetail> createState() => _CreateAdAddJobDetailState();
}

class _CreateAdAddJobDetailState extends State<CreateAdAddJobDetail> {
  String selectedCountryCode = AppMarket.callingCode;

  void updateCountryCode(String newCode) {
    setState(() {
      selectedCountryCode = newCode;
    });
  }

  bool allowWhatsAppContact = false;

  final List<String> productCondition = ['New', 'Old'];
  final List<String> gender = ['Male', 'Female'];
  final List<String> cvRequired = ['Yes', 'No'];

  bool isRemoteJob = false;
  bool hideCompanyName = false;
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
                text: 'Tell us about your Cook',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.largetitle,
                fontWeight: AppFontweight.semi_bold.font,
              ),
              15.height,
              const CreateAdAddProductImage(),
              20.height,
              customTextfield(
                hint: 'Job Title',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.textIcon,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: productCondition,
                hintText: 'Job Rule',
                prefixIcon: AppAssets.engineType,
              ),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: productCondition,
                hintText: 'Industry',
                prefixIcon: AppAssets.industry,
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
                          color: Theme.of(context).colorScheme.primary,
                          height: ResponsiveSize.h * 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: gender,
                hintText: 'Gender',
                prefixIcon: AppAssets.gender,
              ),
              20.height,
              const CreateAdAddJobDetailSelectLanguages(),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: gender,
                hintText: 'Career Level',
                prefixIcon: AppAssets.careerLevel,
              ),
              20.height,
              customTextfield(
                hint: 'Employment Type',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.employmentType,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              10.height,
              Row(
                children: [
                  CustomCheckBox(
                    checkBoxColor: Theme.of(context).colorScheme.primary,
                    onPressed: () {
                      setState(() {
                        isRemoteJob = !isRemoteJob;
                      });
                    },
                    value: isRemoteJob,
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isRemoteJob = !isRemoteJob;
                      });
                    },
                    child: TextWidget(
                      textAlign: TextAlign.start,
                      text: 'Remote Job',
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: AppFontSize.discription,
                      fontWeight: AppFontweight.normal.font,
                    ),
                  ),
                ],
              ),
              10.height,
              customTextfield(
                hint: 'Minimum Work Experience',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.workExperience,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Minimum Eduction Level',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.lawyer,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              TextWidget(
                textAlign: TextAlign.start,
                text:
                    'When User match these key skills, they will be on top of your applicants list',
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: AppFontSize.discription,
                fontWeight: AppFontweight.normal.font,
              ),
              20.height,
              customTextfield(
                hint: 'Skill 1',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.skill,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Skill 2',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.skill,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Skill 3',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.skill,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Skill 4',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.skill,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: cvRequired,
                hintText: 'CV Required',
                prefixIcon: AppAssets.cvRequired,
              ),
              20.height,
              customTextfield(
                hint: 'Monthly Salary',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.monthlySalary,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              const CreateAdAddJobDetailSelectBenefits(),
              20.height,
              customTextfield(
                hint: 'Company Name',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.company,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              10.height,
              Row(
                children: [
                  CustomCheckBox(
                    checkBoxColor: Theme.of(context).colorScheme.primary,
                    onPressed: () {
                      setState(() {
                        hideCompanyName = !hideCompanyName;
                      });
                    },
                    value: hideCompanyName,
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        hideCompanyName = !hideCompanyName;
                      });
                    },
                    child: TextWidget(
                      textAlign: TextAlign.start,
                      text: 'Hide Company Name',
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: AppFontSize.discription,
                      fontWeight: AppFontweight.normal.font,
                    ),
                  ),
                ],
              ),
              10.height,
              customTextfield(
                hint: 'Company Size',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.companySize,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Location',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.locationIcon,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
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
                color: Theme.of(context).colorScheme.onSurface,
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
                    color: Theme.of(context).colorScheme.primary,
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
                            color: Theme.of(context).colorScheme.primary,
                            height: ResponsiveSize.h * 22,
                          ),
                          selectedCountryCode.length > 3 ? 0.width : 5.width,
                          TextWidget(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: AppFontSize.extraSmalldiscription,
                            fontWeight: AppFontweight.medium.font,
                            text: selectedCountryCode,
                          ),
                          SizedBox(
                            height: ResponsiveSize.h * 30,
                            child: VerticalDivider(
                              color: Theme.of(context).colorScheme.outlineVariant,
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
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: AppFontSize.discription,
                        fontWeight: AppFontweight.normal.font,
                        text: 'Allow WhatsApp contact',
                      ),
                    ],
                  ),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      inactiveThumbColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      value: allowWhatsAppContact,
                      onChanged: (value) {
                        setState(() {
                          allowWhatsAppContact = value;
                        });
                      },
                      activeColor: Theme.of(context).colorScheme.primary,
                      activeTrackColor: Theme.of(context).colorScheme.outlineVariant,
                      inactiveTrackColor: Theme.of(context).colorScheme.outlineVariant,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      overlayColor: MaterialStatePropertyAll(Theme.of(context).colorScheme.outlineVariant),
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
