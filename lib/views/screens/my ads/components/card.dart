import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/widgets/advertisement_owner_card.dart';
import 'package:flutter/material.dart';

/// Compatibility wrapper for callers that still provide a Supabase row.
class MyAdsCard extends StatelessWidget {
  final Map<String, dynamic> advertisement;
  final VoidCallback? onDelete;

  const MyAdsCard({
    super.key,
    required this.advertisement,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AdvertisementOwnerCard(
      advertisement: Advertisement.fromJson(advertisement),
      onDelete: onDelete,
    );
  }
}
