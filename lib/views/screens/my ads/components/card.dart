import 'package:classified_marketplace_demo/utils/app_colors.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_btn.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../utils/app_font_sizes.dart';
import '../../../../utils/app_font_weights.dart';
import '../../../../utils/app_images.dart';
import '../../../widgets/custom_text.dart';
import 'delete_add.dart';

class MyAdsCard extends StatelessWidget {
  final String productImage, productName, productDetail, productPrice;
  const MyAdsCard({
    super.key,
    required this.productImage,
    required this.productName,
    required this.productDetail,
    required this.productPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveSize.w * 15,
        vertical: ResponsiveSize.h * 20,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppColors.cardColor,
        border: Border.all(color: AppColors.textFieldBorderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            offset: const Offset(2, 12),
            spreadRadius: 0,
            blurRadius: 20,
            color: const Color(0xff5A75A7).withOpacity(0.1),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: ResponsiveSize.h * 80,
                width: ResponsiveSize.w * 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: AssetImage(productImage),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextWidget(
                          color: AppColors.titleColor,
                          fontSize: AppFontSize.title,
                          fontWeight: AppFontweight.semi_bold.font,
                          text: productName,
                        ),
                        // IconButton(
                        //     onPressed: () {},
                        //     icon: )
                        Image.asset(
                          AppAssets.popup,
                          height: ResponsiveSize.h * 15,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: LimitedLinesText(
                            maxLine: 2,
                            color: AppColors.subtitleColor,
                            fontSize:
                                AppFontSize.extremeSmalldiscription +
                                ResponsiveSize.setSp(1),
                            fontWeight: AppFontweight.normal.font,
                            text: productDetail,
                          ),
                        ),
                        12.width,
                        TextWidget(
                          color: AppColors.redColor,
                          fontSize: AppFontSize.extraSmalldiscription,
                          fontWeight: AppFontweight.semi_bold.font,
                          text: productPrice,
                        ),
                      ],
                    ),
                    6.height,
                    Row(
                      children: [
                        Image.asset(
                          AppAssets.newProduct,
                          height: ResponsiveSize.h * 14,
                        ),
                        5.width,
                        TextWidget(
                          fontSize:
                              AppFontSize.extremeSmalldiscription +
                              ResponsiveSize.setSp(1),
                          color: AppColors.subtitleColor,
                          fontWeight: AppFontweight.medium.font,
                          text: 'New',
                        ),
                        10.width,
                        Image.asset(
                          AppAssets.call,
                          height: ResponsiveSize.h * 14,
                        ),
                        5.width,
                        TextWidget(
                          fontSize:
                              AppFontSize.extremeSmalldiscription +
                              ResponsiveSize.setSp(1),
                          color: AppColors.subtitleColor,
                          fontWeight: AppFontweight.medium.font,
                          text: '03329888123',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.height,
          const Divider(color: AppColors.textFieldBorderColor, thickness: 1),
          10.height,
          Row(
            children: [
              TextWidget(
                color: AppColors.titleColor,
                fontSize: AppFontSize.extraSmalldiscription,
                fontWeight: AppFontweight.semi_bold.font,
                text: 'Active From 03 jun to 03 july',
              ),
            ],
          ),
          10.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                children: [
                  Container(
                    height: ResponsiveSize.h * 30,
                    width: ResponsiveSize.w * 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.8),
                      color: const Color(0xffFFCF25).withOpacity(0.2),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Image.asset(AppAssets.totalChats2),
                      ),
                    ),
                  ),
                  6.width,
                  TextWidget(
                    color: AppColors.titleColor,
                    fontSize:
                        AppFontSize.extremeSmalldiscription +
                        ResponsiveSize.setSp(1),
                    fontWeight: AppFontweight.medium.font,
                    text: '12 Chats',
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    height: ResponsiveSize.h * 30,
                    width: ResponsiveSize.w * 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.8),
                      color: const Color(0xff5669FF).withOpacity(0.2),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Image.asset(AppAssets.callIcon),
                      ),
                    ),
                  ),
                  6.width,
                  TextWidget(
                    color: AppColors.titleColor,
                    fontSize:
                        AppFontSize.extremeSmalldiscription +
                        ResponsiveSize.setSp(1),
                    fontWeight: AppFontweight.medium.font,
                    text: '05 Calls',
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    height: ResponsiveSize.h * 30,
                    width: ResponsiveSize.w * 30,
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
                  6.width,
                  TextWidget(
                    color: AppColors.titleColor,
                    fontSize:
                        AppFontSize.extremeSmalldiscription +
                        ResponsiveSize.setSp(1),
                    fontWeight: AppFontweight.medium.font,
                    text: '12 Messages',
                  ),
                ],
              ),
            ],
          ),
          15.height,
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  centerContent: 'Edit Add',
                  onPressed: () {},
                  buttonColor: AppColors.primaryColor.withOpacity(0.1),
                  textColor: AppColors.primaryColor,
                  height: ResponsiveSize.h * 40,
                ),
              ),
              12.width,
              Expanded(
                child: CustomButton(
                  centerContent: 'Delete Add',
                  onPressed: () {
                    deleteAdDiaglog(context);
                  },
                  buttonColor: AppColors.redColor.withOpacity(0.8),
                  height: ResponsiveSize.h * 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
