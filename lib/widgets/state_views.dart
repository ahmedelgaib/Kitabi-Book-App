import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../services/books_service.dart';

/// Displays a centered loading spinner.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

/// Displays a clear error message mapped from [BooksApiException] + retry button.
class ErrorRetryView extends StatelessWidget {
  final BooksApiException exception;
  final AppStrings strings;
  final VoidCallback onRetry;

  const ErrorRetryView({
    super.key,
    required this.exception,
    required this.strings,
    required this.onRetry,
  });

  String _resolveMessage() {
    switch (exception.type) {
      case ApiErrorType.noInternet:
        return strings.errNoInternet;
      case ApiErrorType.timeout:
        return strings.errTimeout;
      case ApiErrorType.server:
        return strings.errServer(exception.statusCode);
      case ApiErrorType.unknown:
        return strings.errUnknown;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: colorScheme.error,
            ),
            const SizedBox(height: 14),
            Text(
              _resolveMessage(),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.retry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays an illustration and helpful text when a list has no items.
class EmptyStateView extends StatelessWidget {
  final String title;
  final String subtitle;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/empty_books.png',
              width: 180,
              height: 140,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
