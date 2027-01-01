import 'package:classified_marketplace_demo/controllers/home_controller.dart';
import 'package:classified_marketplace_demo/modules/home/advertisement_details_screen.dart';
import 'package:classified_marketplace_demo/core/presentation/marketplace_presenter.dart';
import 'package:classified_marketplace_demo/core/state/async_status.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:classified_marketplace_demo/utils/app_images.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/screens/home/components/appbar/appbar.dart';
import 'package:classified_marketplace_demo/views/widgets/app_search_field.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/category_chip.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:classified_marketplace_demo/views/widgets/marketplace_card.dart';
import 'package:classified_marketplace_demo/views/widgets/section_header.dart';
import 'package:classified_marketplace_demo/widgets/network_banner.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository});

  final MarketplaceRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  final TextEditingController _searchController = TextEditingController();
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<HomeController>()) {
      _controller = Get.find<HomeController>();
    } else {
      _controller = Get.put(HomeController(repository: widget.repository));
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsController) Get.delete<HomeController>();
    super.dispose();
  }

  String _languageCode() =>
      Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';

  Map<String, String> _categoriesById() {
    final language = _languageCode();
    return <String, String>{
      for (final Category category in _controller.categories)
        if (category.id.isNotEmpty) category.id: category.nameFor(language),
    };
  }

  List<String> _metadataFor(
    Advertisement advertisement,
    Map<String, String> categoriesById,
  ) {
    final category = MarketplacePresenter.categoryName(
      advertisement,
      categoriesById,
    );
    final created = MarketplacePresenter.date(advertisement.createdAt);
    return <String>[
      if (category.isNotEmpty) category,
      if (created.isNotEmpty) created,
      if (advertisement.isFeatured) 'Featured',
    ];
  }

  Widget _buildCategories() {
    if (_controller.categoriesLoading.value &&
        _controller.categories.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final error = _controller.categoryError.value;
    if (error != null) {
      return TextButton(
        onPressed: () => _controller.loadCategories(forceRefresh: true),
        child: TextWidget(
          text: error,
          color: Theme.of(context).colorScheme.error,
          fontSize: 13,
        ),
      );
    }

    final language = _languageCode();
    final selected = _controller.categoryId.value;
    final chips = <Widget>[
      CategoryChip(
        image: AppAssets.allCategory,
        title: 'All Items',
        selected: selected == null,
        onTap: () => _controller.selectCategory(null),
      ),
      for (final category in _controller.categories)
        if (category.id.isNotEmpty)
          CategoryChip(
            image: AppAssets.allCategory,
            icon: Icons.category_outlined,
            title: category.nameFor(language),
            selected: selected == category.id,
            onTap: () => _controller.selectCategory(category.id),
          ),
    ];

    if (chips.length == 1) {
      return const SizedBox(
        height: 100,
        child: Center(child: TextWidget(text: 'No categories')),
      );
    }
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: chips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => chips[index],
      ),
    );
  }

  Widget _buildAdvertisements() {
    final status = _controller.advertisementStatus.value;
    if (status == AsyncStatus.initial || status == AsyncStatus.loading) {
      return const SizedBox(
        height: 240,
        child: AppStateView(state: AppViewState.loading),
      );
    }
    if (status == AsyncStatus.error) {
      return SizedBox(
        height: 240,
        child: AppStateView(
          state: AppViewState.error,
          message: _controller.advertisementError.value,
          onRetry: _controller.loadAdvertisements,
        ),
      );
    }

    final advertisements = _controller.advertisements;
    if (advertisements.isEmpty) {
      return const SizedBox(
        height: 240,
        child: AppStateView(
          state: AppViewState.empty,
          title: 'No advertisements found',
          message: 'Try another search or category.',
        ),
      );
    }

    final categoriesById = _categoriesById();
    return Column(
      children: [
        for (final advertisement in advertisements) ...[
          MarketplaceCard(
            image: MarketplacePresenter.imageUrl(advertisement),
            title: advertisement.displayTitle,
            price: advertisement.price == null
                ? null
                : MarketplacePresenter.formatPrice(advertisement),
            metadata: _metadataFor(advertisement, categoriesById),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AdvertisementDetailsScreen(
                  advertisement: advertisement,
                ),
              ),
            ),
            width: double.infinity,
            height: 210,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(96),
        child: const HomeAppBar(),
      ),
      body: Obx(
        (_) => SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppResponsive.maxContentWidth,
              ),
              child: RefreshIndicator(
                onRefresh: _controller.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppResponsive.pagePadding(context),
                    16,
                    AppResponsive.pagePadding(context),
                    32,
                  ),
                  children: [
                    AppSearchField(
                      controller: _searchController,
                      onChanged: _controller.onQueryChanged,
                      onSubmitted: _controller.search,
                    ),
                    if (_controller.advertisementsFromCache.value ||
                        _controller.categoriesFromCache.value) ...[
                      NetworkBanner(
                        message:
                            'Showing saved public data. Reconnect and retry to refresh.',
                        onRetry: _controller.refresh,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    const SectionHeader(title: 'Category'),
                    const SizedBox(height: AppSpacing.md),
                    _buildCategories(),
                    const SizedBox(height: AppSpacing.xxl),
                    const SectionHeader(title: 'Latest advertisements'),
                    const SizedBox(height: AppSpacing.lg),
                    _buildAdvertisements(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
