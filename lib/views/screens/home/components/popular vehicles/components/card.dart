import 'package:classified_marketplace_demo/views/widgets/marketplace_card.dart';
import 'package:flutter/material.dart';

class HomePopularVehiclescard extends StatelessWidget {
  final String productImage;
  final String productName;
  final String productPrice;

  const HomePopularVehiclescard({
    super.key,
    required this.productImage,
    required this.productName,
    required this.productPrice,
  });

  @override
  Widget build(BuildContext context) {
    return MarketplaceCard(
      image: productImage,
      title: productName,
      price: productPrice,
      metadata: const <String>['123000 km', 'Automatic'],
    );
  }
}
