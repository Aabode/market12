import 'package:classified_marketplace_demo/controllers/my_ads_controller.dart';
import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/screens/my%20ads/components/delete_add.dart';
import 'package:classified_marketplace_demo/views/widgets/app_state_view.dart';
import 'package:classified_marketplace_demo/views/widgets/auth_required_view.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:classified_marketplace_demo/widgets/advertisement_owner_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({
    super.key,
    this.repository,
    this.authService,
  });

  final MarketplaceRepository? repository;
  final AuthService? authService;

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  late final MyAdsController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<MyAdsController>()) {
      _controller = Get.find<MyAdsController>();
    } else {
      _controller = Get.put(
        MyAdsController(
          repository: widget.repository,
          authService: widget.authService,
        ),
      );
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) Get.delete<MyAdsController>();
    super.dispose();
  }

  Future<void> _openSignIn() async {
    final auth = widget.authService ??
        (Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null);
    if (auth == null) return;
    final signedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(authService: auth),
      ),
    );
    if (signedIn == true && mounted) {
      await _controller.loadAdvertisements();
    }
  }

  Future<void> _deleteAdvertisement(Advertisement advertisement) async {
    final confirmed = await deleteAdDiaglog(context);
    if (confirmed != true || !mounted) return;
    try {
      await _controller.deleteAdvertisement(advertisement.id);
    } on AppError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The advertisement could not be deleted.'),
          ),
        );
      }
    }
  }

  Widget _buildContent() {
    if (_controller.loading.value) {
      return const SizedBox(
        height: 280,
        child: AppStateView(state: AppViewState.loading),
      );
    }
    if (_controller.isSignedOut) {
      return SizedBox(
        height: 280,
        child: AuthRequiredView(
          message: 'Sign in to view your advertisements.',
          onSignIn: _openSignIn,
        ),
      );
    }
    final error = _controller.error.value;
    if (error != null) {
      return SizedBox(
        height: 280,
        child: AppStateView(
          state: AppViewState.error,
          message: error,
          onRetry: _controller.loadAdvertisements,
        ),
      );
    }

    final advertisements = _controller.advertisements;
    if (advertisements.isEmpty) {
      return const SizedBox(
        height: 280,
        child: AppStateView(
          state: AppViewState.empty,
          title: 'No advertisements yet',
          message: 'Create your first ad to see it here.',
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWidget(
          text: 'All Ads',
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final advertisement in advertisements) ...[
          AdvertisementOwnerCard(
            advertisement: advertisement,
            onDelete: _controller.deleting.value
                ? null
                : () => _deleteAdvertisement(advertisement),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Obx(
        (_) => AppBar(
          automaticallyImplyLeading: false,
          title: const Text('My Adds'),
          actions: [
            IconButton(
              tooltip: 'Refresh',
              onPressed: _controller.loading.value
                  ? null
                  : _controller.loadAdvertisements,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
      ),
      body: Obx(
        (_) => SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppResponsive.maxContentWidth,
              ),
              child: RefreshIndicator(
                onRefresh: _controller.loadAdvertisements,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(AppResponsive.pagePadding(context)),
                  children: [_buildContent()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
