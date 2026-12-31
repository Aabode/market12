import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../../../../utils/app_images.dart';
import '../../../../../../utils/responsive_sizes.dart';

// ignore: must_be_immutable
class HomeCommercialcard extends StatelessWidget {
  final String productImage;
  const HomeCommercialcard({super.key, required this.productImage});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ResponsiveSize.w * 110,
      height: ResponsiveSize.h * 190,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: AssetImage(productImage),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
          8.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
              12.width,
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
            ],
          ),
        ],
      ),
    );
  }
}
