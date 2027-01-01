import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/modules/home/advertisement_details_screen.dart';
import 'package:classified_marketplace_demo/core/presentation/marketplace_presenter.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Advertisement>> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = _load();
  }

  Future<List<Advertisement>> _load() =>
      Get.find<MarketplaceRepository>().fetchFavoriteAdvertisements();

  Future<void> _remove(Advertisement advertisement) async {
    try {
      await Get.find<MarketplaceRepository>()
          .removeFavorite(advertisement.id);
      if (mounted) setState(() => _favorites = _load());
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  String _tr(BuildContext context, String value) =>
      AppLocalization.translate(value, context);

  @override
  Widget build(BuildContext context) {
    String tr(String value) => _tr(context, value);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Favorites'))),
      body: FutureBuilder<List<Advertisement>>(
        future: _favorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AppStateView(state: AppViewState.loading);
          }
          if (snapshot.hasError) {
            return AppStateView(
              state: AppViewState.error,
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _favorites = _load()),
            );
          }
          final items = snapshot.data ?? const <Advertisement>[];
          if (items.isEmpty) {
            return AppStateView(
              state: AppViewState.empty,
              title: tr('No saved advertisements'),
              message: tr('Advertisements you save will appear here.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppSpacing.lg),
            itemBuilder: (context, index) {
              final advertisement = items[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: Text(advertisement.displayTitle),
                  subtitle: Text(
                    MarketplacePresenter.formatPrice(advertisement),
                  ),
                  trailing: IconButton(
                    tooltip: tr('Remove favorite'),
                    onPressed: () => _remove(advertisement),
                    icon: const Icon(Icons.delete_outline),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AdvertisementDetailsScreen(
                        advertisement: advertisement,
                      ),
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
