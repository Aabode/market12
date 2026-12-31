import 'package:classified_marketplace_demo/views/screens/notification/components/card.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_appbar.dart';
import 'package:classified_marketplace_demo/views/widgets/sizedbox_extention.dart';
import 'package:flutter/material.dart';
import '../../../utils/responsive_sizes.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(ResponsiveSize.h * 100),
        child: CustomAppBar(title: 'Notifications'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenPadding),
          child: Column(
            children: [
              10.height,
              ListView.builder(
                itemCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemBuilder: (BuildContext context, int index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      top: index == 0 ? 0 : ResponsiveSize.h * 10,
                    ),
                    child: const NotificationCard(
                      message: 'Update Your Profile Information',
                      time: '34 min ago',
                    ),
                  );
                },
              ),
              20.height,
            ],
          ),
        ),
      ),
    );
  }
}
