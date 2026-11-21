import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Friendly retry state with optional details shown only in debug builds.
class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.title,
    required this.message,
    this.onRetry,
    this.debugDetails,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? debugDetails;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.cloud_off_rounded,
        size: 42,
        color: Theme.of(context).colorScheme.error,
      ),
      const SizedBox(height: 14),
      Text(
        title,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 6),
      Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      if (kDebugMode && debugDetails != null) ...[
        const SizedBox(height: 10),
        SelectableText(debugDetails!, textAlign: TextAlign.center),
      ],
      if (onRetry != null) ...[
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      ],
    ],
  );
}
