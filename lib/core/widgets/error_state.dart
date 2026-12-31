import 'package:flutter/material.dart';
import 'package:sparetrack/core/errors/failure.dart';

/// Tampilan kondisi error dengan pesan berbahasa Indonesia dan tombol "Coba lagi".
class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.failure,
    super.key,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final Failure failure;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
