import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../state/load_state.dart';
import 'app_button.dart';

/// Общий центрированный экранный блок для загрузки, ошибки и пустого списка.
class LoadStateView extends StatelessWidget {
  const LoadStateView({
    required this.state,
    required this.title,
    required this.message,
    this.onRetry,
    this.debugDetails,
    super.key,
  });

  final LoadState state;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? debugDetails;

  @override
  Widget build(BuildContext context) {
    final icon = switch (state) {
      LoadState.loading => null,
      LoadState.loaded => Icons.check_circle_outline_rounded,
      LoadState.empty => Icons.travel_explore_rounded,
      LoadState.error => Icons.cloud_off_rounded,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state == LoadState.loading)
                CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary,
                )
              else
                Icon(
                  icon,
                  size: 42,
                  color: Theme.of(context).colorScheme.primary,
                ),
              const SizedBox(height: 16),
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
                SelectableText(
                  debugDetails!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
              if (state == LoadState.error && onRetry != null) ...[
                const SizedBox(height: 18),
                AppButton(
                  label: 'Try again',
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry!,
                  expand: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
