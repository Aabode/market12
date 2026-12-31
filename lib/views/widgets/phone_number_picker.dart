import 'package:country_pickers/country.dart';
import 'package:country_pickers/country_pickers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_font_sizes.dart';
import '../../utils/app_font_weights.dart';
import 'custom_text.dart';

class PhoneNumberPicker extends StatefulWidget {
  final Function(String) onCountryCodeSelected;
  const PhoneNumberPicker({super.key, required this.onCountryCodeSelected});

  @override
  State<PhoneNumberPicker> createState() => _PhoneNumberPickerState();
}

class _PhoneNumberPickerState extends State<PhoneNumberPicker> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 500,
        height: MediaQuery.of(context).size.height * 0.7,
        child: CountryPickerDialog(
          isSearchable: true,
          searchFilter: (Country country, String searchWord) {
            return country.name.toLowerCase().contains(
                  searchWord.toLowerCase(),
                ) ||
                country.phoneCode.contains(searchWord);
          },
          title: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextWidget(
              text: 'Select Country',
              fontSize: AppFontSize.title,
              fontWeight: AppFontweight.medium.font,
              color: AppColors.titleColor,
            ),
          ),
          searchInputDecoration: InputDecoration(
            constraints: BoxConstraints.tight(const Size.fromHeight(50)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.subtitleColor,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.subtitleColor,
                width: 1,
              ),
            ),
            labelText: 'Search Country',
            labelStyle: GoogleFonts.baloo2(
              fontSize: AppFontSize.discription,
              color: AppColors.titleColor,
            ),
          ),
          onValuePicked: (Country country) {
            setState(() {
              widget.onCountryCodeSelected('+${country.phoneCode}');
            });
          },
          itemBuilder: (Country country) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CountryPickerUtils.getDefaultFlagImage(country),
                const SizedBox(width: 8.0),
                TextWidget(
                  text: country.phoneCode,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.titleColor,
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: TextWidget(
                    text: country.name,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.titleColor,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

  // Future<void> showPhoneNumberPicker(BuildContext context) async {
   
  // }