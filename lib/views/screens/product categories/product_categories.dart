import 'package:classified_marketplace_demo/controllers/home_controller.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository_typed.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/utils/responsive_sizes.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductCategoriesScreen extends StatefulWidget {
  const ProductCategoriesScreen({super.key});

  @override
  State<ProductCategoriesScreen> createState() =>
      _ProductCategoriesScreenState();
}

class _ProductCategoriesScreenState extends State<ProductCategoriesScreen> {
  late Future<List<Category>> _categories;

  @override
  void initState() {
    super.initState();
    _categories = _loadCategories();
  }

  Future<List<Category>> _loadCategories() async {
    final result =
        await Get.find<MarketplaceRepository>().fetchCategoryModelsWithCache();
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

  void _openCategory(Category category) {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().selectCategory(category.id);
      Get.toNamed(AppRouteNames.home);
    } else {
      Get.toNamed(AppRouteNames.home, arguments: category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    final columns = width >= 900 ? 5 : width >= 600 ? 4 : 2;
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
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
          return GridView.builder(
            padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
            itemCount: categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: 142,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  onTap: () => _openCategory(category),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _icons[category.icon] ?? Icons.category_outlined,
                          size: 34,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          category.nameFor(language),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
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
