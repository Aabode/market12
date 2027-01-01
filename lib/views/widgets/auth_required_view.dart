import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'custom_text.dart';

/// Shown instead of exposing an authenticated screen's data to anonymous users.
class AuthRequiredView extends StatelessWidget {
  final String message;
  final VoidCallback onSignIn;

  const AuthRequiredView({
    super.key,
    required this.message,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 42,
              color: scheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextWidget(
              text: message,
              color: scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onSignIn,
              child: TextWidget(
                text: 'Sign in',
                color: scheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
