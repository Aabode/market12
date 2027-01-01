import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:classified_marketplace_demo/modules/create_ad/create_advertisement_screen.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreateAdCategoryScreen extends StatefulWidget {
  const CreateAdCategoryScreen({super.key});

  @override
  State<CreateAdCategoryScreen> createState() => _CreateAdCategoryScreenState();
}

class _CreateAdCategoryScreenState extends State<CreateAdCategoryScreen> {
  late Future<List<Category>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    final repository = Get.find<MarketplaceRepository>();
    final result = await repository.fetchCategoryModelsWithCache();
    return result.value;
  }

  static const Map<String, IconData> _icons = <String, IconData>{
    'directions_car': Icons.directions_car_outlined,
    'smartphone': Icons.smartphone,
    'devices': Icons.devices_outlined,
    'computer': Icons.computer_outlined,
    'chair': Icons.chair_outlined,
    'checkroom': Icons.checkroom,
    'home': Icons.home_outlined,
    'work': Icons.work_outline,
    'handyman': Icons.handyman,
    'agriculture': Icons.agriculture,
    'pets': Icons.pets,
    'sports_soccer': Icons.sports_soccer,
  };

  @override
  Widget build(BuildContext context) {
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalization.translate('Create advertisement', context)),
      ),
      body: FutureBuilder<List<Category>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AppStateView(state: AppViewState.loading);
          }
          if (snapshot.hasError) {
            return AppStateView(
              state: AppViewState.error,
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _categories = _loadCategories()),
            );
          }
          final categories = snapshot.data ?? const <Category>[];
          if (categories.isEmpty) {
            return const AppStateView(
              state: AppViewState.empty,
              title: 'No categories',
              message: 'Categories are not available yet.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    _icons[category.icon] ?? Icons.category_outlined,
                    color: scheme.primary,
                  ),
                  title: Text(category.nameFor(language)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to<void>(
                    () => CreateAdvertisementScreen(category: category),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
