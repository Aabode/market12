import 'package:classified_marketplace_demo/core/presentation/marketplace_presenter.dart';
import 'package:classified_marketplace_demo/core/validation/user_input_validator.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/models/advertisement.dart';
import 'package:classified_marketplace_demo/modules/messages/conversation_screens.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/image_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:classified_marketplace_demo/views/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Public advertisement details and the entry point for safety reporting.
class AdvertisementDetailsScreen extends StatelessWidget {
  const AdvertisementDetailsScreen({
    super.key,
    required this.advertisement,
    this.repository,
    this.authService,
  });

  final Advertisement advertisement;
  final MarketplaceRepository? repository;
  final AuthService? authService;

  MarketplaceRepository? get _repository {
    if (repository != null) return repository;
    return Get.isRegistered<MarketplaceRepository>()
        ? Get.find<MarketplaceRepository>()
        : null;
  }

  AuthService? get _auth {
    if (authService != null) return authService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  Future<void> _openReport(BuildContext context) async {
    try {
      if (_auth?.currentUser?.id == advertisement.ownerId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You cannot report your own advertisement.'),
          ),
        );
        return;
      }
    } on Object {
      // The server remains authoritative if Auth is temporarily unavailable.
    }
    final repo = _repository;
    if (repo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reporting is currently unavailable.')),
      );
      return;
    }
    final reported = await showDialog<bool>(
      context: context,
      builder: (_) => _ReportAdvertisementDialog(
        advertisementId: advertisement.id,
        repository: repo,
        authService: _auth,
      ),
    );
    if (reported == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you. The report was submitted.')),
      );
    }
  }

  Future<void> _contactSeller(BuildContext context) async {
    final repo = _repository;
    if (repo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Messaging is currently unavailable.')),
      );
      return;
    }
    final auth = _auth;
    if (auth?.currentUser == null) {
      if (auth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please sign in to contact the seller.')),
        );
        return;
      }
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => AuthScreen(authService: auth),
        ),
      );
      if (!context.mounted || auth.currentUser == null) return;
    }
    try {
      final conversationId = await repo.createConversation(advertisement.id);
      if (!context.mounted) return;
      Get.to<void>(
        () => ConversationThreadScreen(
          conversationId: conversationId,
          title: advertisement.displayTitle,
        ),
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final description = advertisement.description?.trim() ?? '';
    final moderationNote = advertisement.moderationNote?.trim() ?? '';
    final publishedAt = advertisement.publishedAt ?? advertisement.createdAt;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advertisement'),
        actions: [
          _FavoriteButton(
            advertisementId: advertisement.id,
            repository: _repository,
            authService: _auth,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
              _AdvertisementImageGallery(
                advertisementId: advertisement.id,
                fallbackUrl: advertisement.imageUrl,
              ),
            const SizedBox(height: 24),
            Text(
              advertisement.displayTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              MarketplacePresenter.formatPrice(advertisement),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: scheme.primary,
                  ),
            ),
            if (advertisement.condition != 'not_applicable')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${AppLocalization.translate('Condition', context)}: '
                  '${AppLocalization.translate(advertisement.condition, context)}',
                ),
              ),
            if (advertisement.provinceNameFor(language) != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${AppLocalization.translate('Location', context)}: '
                  '${advertisement.provinceNameFor(language)}'
                  '${advertisement.cityNameFor(language) == null ? '' : ', ${advertisement.cityNameFor(language)}'}',
                ),
              ),
            if (publishedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${AppLocalization.translate('Published', context)}: '
                  '${MarketplacePresenter.date(publishedAt)}',
                ),
              ),
            const SizedBox(height: 16),
            Chip(
              label: Text('Moderation status: ${advertisement.status}'),
              backgroundColor: scheme.secondaryContainer,
              labelStyle: TextStyle(color: scheme.onSecondaryContainer),
            ),
            if (advertisement.status != 'approved' && moderationNote.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Moderation note: $moderationNote',
                style: TextStyle(color: scheme.error),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              description.isEmpty ? 'No description provided.' : description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => _contactSeller(context),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Contact seller'),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _openReport(context),
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Report advertisement'),
            ),
            const SizedBox(height: 8),
            Text(
              'Reports are private to administrators. Do not include passwords, '
              'tokens, or private message contents.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvertisementImageGallery extends StatefulWidget {
  const _AdvertisementImageGallery({
    required this.advertisementId,
    this.fallbackUrl,
  });

  final String advertisementId;
  final String? fallbackUrl;

  @override
  State<_AdvertisementImageGallery> createState() =>
      _AdvertisementImageGalleryState();
}

class _AdvertisementImageGalleryState
    extends State<_AdvertisementImageGallery> {
  late Future<List<String>> _images;

  @override
  void initState() {
    super.initState();
    _images = _loadImages();
  }

  Future<List<String>> _loadImages() async {
    if (!Get.isRegistered<ImageService>()) {
      return widget.fallbackUrl == null ? <String>[] : <String>[widget.fallbackUrl!];
    }
    final service = Get.find<ImageService>();
    final rows = await service.fetchAdvertisementImages(widget.advertisementId);
    final paths = rows
        .map((row) => row['storage_path']?.toString())
        .whereType<String>()
        .where(ImageService.isSafeAdvertisementPath)
        .toList(growable: false);
    final urls = await Future.wait<String>(
      paths.map((path) => service.getAdvertisementImageSignedUrl(path)),
    );
    if (urls.isNotEmpty) return urls;
    return widget.fallbackUrl == null ? <String>[] : <String>[widget.fallbackUrl!];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<List<String>>(
      future: _images,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SizedBox(
            height: 180,
            child: AppStateView(
              state: AppViewState.error,
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _images = _loadImages()),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final images = snapshot.data ?? const <String>[];
        if (images.isEmpty) {
          return Container(
            height: 180,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.image_outlined,
              size: 48,
              color: scheme.onPrimaryContainer,
            ),
          );
        }
        return SizedBox(
          height: 240,
          child: PageView.builder(
            itemCount: images.length,
            itemBuilder: (context, index) => ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AppImage(
                images[index],
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FavoriteButton extends StatefulWidget {
  const _FavoriteButton({
    required this.advertisementId,
    required this.repository,
    required this.authService,
  });

  final String advertisementId;
  final MarketplaceRepository? repository;
  final AuthService? authService;

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  bool _favorite = false;
  bool _busy = false;

  MarketplaceRepository? get _repository =>
      widget.repository ??
      (Get.isRegistered<MarketplaceRepository>()
          ? Get.find<MarketplaceRepository>()
          : null);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (SupabaseService.client?.auth.currentUser == null) return;
    try {
      final favorite =
          await _repository?.isFavorite(widget.advertisementId) ?? false;
      if (mounted) setState(() => _favorite = favorite);
    } on Object {
      // The state remains unsaved until the authenticated query succeeds.
    }
  }

  Future<void> _toggle() async {
    final repository = _repository;
    if (repository == null) return;
    final auth = widget.authService;
    if (auth?.currentUser == null) {
      if (auth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please sign in to save favorites.')),
        );
        return;
      }
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => AuthScreen(authService: auth),
        ),
      );
      if (!mounted || auth.currentUser == null) return;
    }
    setState(() => _busy = true);
    try {
      final favorite = await repository.toggleFavorite(widget.advertisementId);
      if (mounted) setState(() => _favorite = favorite);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: _favorite ? 'Remove favorite' : 'Add favorite',
        onPressed: _busy ? null : _toggle,
        icon: _busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(_favorite ? Icons.favorite : Icons.favorite_border),
      );
}

class _ReportAdvertisementDialog extends StatefulWidget {
  const _ReportAdvertisementDialog({
    required this.advertisementId,
    required this.repository,
    this.authService,
  });

  final String advertisementId;
  final MarketplaceRepository repository;
  final AuthService? authService;

  @override
  State<_ReportAdvertisementDialog> createState() =>
      _ReportAdvertisementDialogState();
}

class _ReportAdvertisementDialogState extends State<_ReportAdvertisementDialog> {
  final _detailsController = TextEditingController();
  String? _reason;
  bool _busy = false;
  String? _error;

  AuthService? get _auth {
    if (widget.authService != null) return widget.authService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  bool get _signedIn {
    try {
      return _auth?.currentUser != null;
    } on Object {
      return false;
    }
  }

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _openSignIn() async {
    final auth = _auth;
    if (auth == null) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(authService: auth),
      ),
    );
    if (mounted) setState(() => _error = null);
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!_signedIn) {
      setState(() => _error = 'Please sign in to submit a report.');
      return;
    }
    final reason = _reason;
    if (reason == null) {
      setState(() => _error = 'Choose a valid report reason.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.submitReport(
        advertisementId: widget.advertisementId,
        reason: reason,
        details: _detailsController.text,
      );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = AppErrorHandler.from(
            error,
            fallback: 'The report could not be submitted. Please try again.',
          ).message;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report advertisement'),
      content: SingleChildScrollView(
        child: !_signedIn
            ? const Text('Please sign in to report an advertisement.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _reason,
                    decoration: const InputDecoration(
                      labelText: 'Reason',
                      border: OutlineInputBorder(),
                    ),
                    items: UserInputValidator.reportReasonLabels.entries
                        .map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _busy
                        ? null
                        : (value) {
                            if (value != null) setState(() => _reason = value);
                          },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _detailsController,
                    enabled: !_busy,
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Details (optional)',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  if (_busy) const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        if (!_signedIn)
          FilledButton(onPressed: _openSignIn, child: const Text('Sign in'))
        else
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Submitting…' : 'Submit report'),
          ),
      ],
    );
  }
}
