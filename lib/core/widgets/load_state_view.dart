import 'package:flutter/material.dart';

import '../state/load_state.dart';
import 'empty_state.dart';
import 'error_state.dart';
import 'skeleton_box.dart';

/// Общий центрированный экранный блок для загрузки, ошибки и пустого списка.
class LoadStateView extends StatelessWidget {
  const LoadStateView({
    required this.state,
    required this.title,
    required this.message,
    this.onRetry,
    this.debugDetails,
    this.action,
    super.key,
  });

  final LoadState state;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? debugDetails;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: switch (state) {
            LoadState.loading => const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SkeletonBox(width: 48, height: 48, radius: 24),
                const SizedBox(height: 16),
                const SkeletonBox(width: 190, height: 18),
                const SizedBox(height: 10),
                const SkeletonBox(width: 280, height: 12),
                const SizedBox(height: 8),
                const SkeletonBox(width: 220, height: 12),
              ],
            ),
            LoadState.empty => EmptyState(
              title: title,
              message: message,
              action: action,
            ),
            LoadState.error => ErrorState(
              title: title,
              message: message,
              debugDetails: debugDetails,
              onRetry: onRetry,
            ),
            LoadState.loaded => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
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
              ],
            ),
          },
        ),
      ),
    );
  }
}
