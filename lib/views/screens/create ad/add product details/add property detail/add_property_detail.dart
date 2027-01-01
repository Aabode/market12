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
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_textfield.dart';
import '../../../../widgets/navigation_transitions.dart';
import '../../../../widgets/phone_number_picker.dart';
import '../components/add_product_image.dart';
import '../components/dropdown.dart';
import 'components/additional_info.dart';

class CreateAdAddPropertyDetail extends StatefulWidget {
  const CreateAdAddPropertyDetail({super.key});

  @override
  State<CreateAdAddPropertyDetail> createState() =>
      _CreateAdAddPropertyDetailState();
}

class _CreateAdAddPropertyDetailState extends State<CreateAdAddPropertyDetail> {
  String selectedCountryCode = AppMarket.callingCode;

  void updateCountryCode(String newCode) {
    setState(() {
      selectedCountryCode = newCode;
    });
  }

  bool allowWhatsAppContact = false;
  final List<String> isfurnished = ['Yes', 'No'];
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
                text: 'Tell us about your Apartment',
                color: Theme.of(context).colorScheme.onSurface,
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
              customTextfield(
                hint: 'Size',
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
                keyboardType: TextInputType.number,
                hint: 'Total Closing Fee',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.closingFee,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Bedrooms',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.bedroom,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Bathrooms',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.bathroom,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                hint: 'Ready by',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.date,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              CreateAdAddDetailDropDownButton(
                items: isfurnished,
                hintText: 'Is it furnished?',
                prefixIcon: AppAssets.newProduct,
              ),
              20.height,
              customTextfield(
                hint: 'Property Reference ID',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.propertyReferenceId,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Buyer Transfer Fee',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.buyerTransferFee,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Seller Transfer Fee',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.sellerTransferFee,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Maintenance Fee',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.maintenanceFee,
                    color: Theme.of(context).colorScheme.primary,
                    height: ResponsiveSize.h * 22,
                  ),
                ),
              ),
              20.height,
              customTextfield(
                keyboardType: TextInputType.number,
                hint: 'Price',
                prefixWidget: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    AppAssets.price,
                    color: Theme.of(context).colorScheme.primary,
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
                          color: Theme.of(context).colorScheme.primary,
                          height: ResponsiveSize.h * 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              20.height,
              const CreateAdAddPropertyDetailAdditionalInfo(),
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
