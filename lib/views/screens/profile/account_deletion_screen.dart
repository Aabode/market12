import 'package:classified_marketplace_demo/data/local/public_marketplace_cache.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/public_category_cache.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/views/screens/authentication/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Explicit, irreversible self-service account deletion flow.
class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({
    super.key,
    this.authService,
    this.publicCache,
    this.publicCategoryCache,
  });

  final AuthService? authService;
  final PublicMarketplaceCache? publicCache;
  final PublicCategoryCache? publicCategoryCache;

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final _confirmationController = TextEditingController();
  bool _busy = false;
  String? _error;

  AuthService? get _auth {
    if (widget.authService != null) return widget.authService;
    return Get.isRegistered<AuthService>() ? Get.find<AuthService>() : null;
  }

  PublicMarketplaceCache? get _publicCache {
    if (widget.publicCache != null) return widget.publicCache;
    return Get.isRegistered<PublicMarketplaceCache>()
        ? Get.find<PublicMarketplaceCache>()
        : null;
  }

  PublicCategoryCache? get _publicCategoryCache {
    if (widget.publicCategoryCache != null) {
      return widget.publicCategoryCache;
    }
    if (Get.isRegistered<PublicCategoryCache>()) {
      return Get.find<PublicCategoryCache>();
    }
    if (Get.isRegistered<MarketplaceRepository>()) {
      return Get.find<MarketplaceRepository>().categoryCache;
    }
    return null;
  }

  bool get _configured =>
      widget.authService != null || SupabaseService.isInitialized;

  bool get _signedIn {
    try {
      return _auth?.currentUser != null;
    } on Object {
      return false;
    }
  }

  @override
  void dispose() {
    _confirmationController.dispose();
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

  Future<void> _deleteAccount() async {
    if (_busy) return;
    final auth = _auth;
    if (auth == null || !_signedIn) {
      setState(() => _error = 'Please sign in again.');
      return;
    }
    if (_confirmationController.text !=
        AuthService.deleteConfirmationPhrase) {
      setState(() =>
          _error = 'Type DELETE MY ACCOUNT to confirm deletion.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await auth.deleteOwnAccount(
        confirmation: _confirmationController.text,
      );
      final cache = _publicCache;
      if (cache != null) {
        try {
          await cache.clear();
        } on Object {
          // The server deletion already succeeded; cache clearing is best-effort.
        }
      }
      try {
        _publicCategoryCache?.clear();
      } on Object {
        // The in-memory category cache is refreshed on the next public load.
      }
      if (mounted) Navigator.pop(context, true);
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _error = AppErrorHandler.from(
            error,
            fallback: 'The account could not be deleted. Please try again.',
          ).message;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Delete account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: !_configured || _auth == null
                  ? Text(
                      'Supabase is not configured. Account deletion is '
                      'unavailable until authentication is configured.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    )
                  : !_signedIn
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock_outline, size: 48),
                            const SizedBox(height: 16),
                            const Text(
                              'Sign in to manage or permanently delete your '
                              'account.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: _openSignIn,
                              child: const Text('Sign in'),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Permanently delete your account?',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 16),
                            Card(
                              color: scheme.errorContainer,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'This cannot be undone. Your profile, '
                                  'advertisements, conversations, messages, '
                                  'reports, and app-owned private images will '
                                  'be deleted through the backend flow.',
                                  style: TextStyle(
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Type DELETE MY ACCOUNT below to confirm.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmationController,
                              enabled: !_busy,
                              autocorrect: false,
                              enableSuggestions: false,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Confirmation phrase',
                                border: OutlineInputBorder(),
                              ),
                              onFieldSubmitted: (_) => _deleteAccount(),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                style: TextStyle(color: scheme.error),
                              ),
                            ],
                            const SizedBox(height: 20),
                            if (_busy) const LinearProgressIndicator(),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _busy ? null : _deleteAccount,
                              style: FilledButton.styleFrom(
                                backgroundColor: scheme.error,
                                foregroundColor: scheme.onError,
                              ),
                              child: Text(
                                _busy ? 'Deleting…' : 'Delete my account',
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
            ),
          ),
        ),
      ),
    );
  }
}
