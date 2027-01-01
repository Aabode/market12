import 'package:flutter/material.dart';
import '../../models/onboarding_model.dart';
import '../../utils/app_market.dart';
import '../../theme/app_theme.dart';
import 'app_state_view.dart';
import 'marketplace_card.dart';
import 'section_header.dart';

class MarketplaceSection extends StatelessWidget {
  final String title;
  final List<OnBoardingScreenModel> items;
  final num? price;
  final List<String> metadata;
  final VoidCallback? onShowAll;
  final AppViewState state;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const MarketplaceSection({
    super.key,
    required this.title,
    this.items = const <OnBoardingScreenModel>[],
    this.price,
    this.metadata = const <String>[],
    this.onShowAll,
    this.state = AppViewState.success,
    this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final amount = price;
    final formattedPrice = amount == null ? null : AppMarket.formatPrice(amount);

    Widget content;
    if (state != AppViewState.success) {
      content = AppStateView(
        state: state,
        message: state == AppViewState.error
            ? errorMessage
            : state == AppViewState.empty
                ? 'No advertisements yet'
                : null,
        onRetry: onRetry,
      );
    } else if (items.isEmpty) {
      content = const AppStateView(
        state: AppViewState.empty,
        title: 'No advertisements yet',
        message: 'No items found',
      );
    } else {
      content = SizedBox(
        height: AppResponsive.cardHeight(context) + 8,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(width: 12),
          itemBuilder: (context, index) => MarketplaceCard(
            image: items[index].image,
            title: items[index].title,
            price: formattedPrice,
            metadata: metadata,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, onShowAll: onShowAll),
        const SizedBox(height: 12),
        content,
      ],
    );
  }
}
