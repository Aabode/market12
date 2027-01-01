import 'package:flutter/material.dart';
import 'package:classified_marketplace_demo/theme/app_theme.dart';
import 'custom_text.dart';

enum AppViewState { loading, empty, error, success }

/// Reusable loading, empty, error and success presentation for data screens.
class AppStateView extends StatelessWidget {
  final AppViewState state;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final Widget? child;

  const AppStateView({
    super.key,
    required this.state,
    this.title,
    this.message,
    this.onRetry,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (state == AppViewState.success && child != null) return child!;

    final scheme = Theme.of(context).colorScheme;
    final isLoading = state == AppViewState.loading;
    final isError = state == AppViewState.error;
    final isSuccess = state == AppViewState.success;
    final defaultTitle = isLoading
        ? 'Loading'
        : isError
            ? 'Something went wrong'
            : isSuccess
                ? 'Success'
                : 'No items found';
    final icon = isLoading
        ? null
        : Icon(
            isError
                ? Icons.error_outline_rounded
                : isSuccess
                    ? Icons.check_circle_outline_rounded
                    : Icons.inbox_outlined,
            size: 42,
            color: isError ? scheme.error : scheme.onSurfaceVariant,
          );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Center(
        key: ValueKey<AppViewState>(state),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                icon!,
              const SizedBox(height: AppSpacing.md),
              TextWidget(
                text: title ?? defaultTitle,
                color: scheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.xs),
                TextWidget(
                  text: message,
                  color: scheme.onSurfaceVariant,
                  fontSize: 13,
                  textAlign: TextAlign.center,
                ),
              ],
              if (isError && onRetry != null) ...[
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: onRetry,
                  child: TextWidget(
                    text: 'Try again',
                    color: scheme.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
