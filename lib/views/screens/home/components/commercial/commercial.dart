import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'components/card.dart';

class HomeCommercial extends StatelessWidget {
  const HomeCommercial({super.key});

  static const List<String> commercialList = <String>[
    AppAssets.commercial1,
    AppAssets.commercial2,
    AppAssets.commercial3,
    AppAssets.commercial4,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Commercial'),
        const SizedBox(height: 12),
        if (commercialList.isEmpty)
          const AppStateView(
            state: AppViewState.empty,
            title: 'No advertisements yet',
            message: 'No items found',
          )
        else
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: commercialList.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: 12),
              itemBuilder: (context, index) => HomeCommercialcard(
                productImage: commercialList[index],
              ),
            ),
          ),
      ],
    );
  }
}
