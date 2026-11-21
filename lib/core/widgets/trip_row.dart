import 'package:flutter/material.dart';

import '../../features/trips/domain/trip.dart';
import '../theme/app_colors.dart';
import 'progress_line.dart';
import 'trip_photo.dart';

/// Строка поездки для списка и двухколоночной сетки.
class TripRow extends StatelessWidget {
  const TripRow({
    required this.trip,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.onLongPress,
    super.key,
  });

  final Trip trip;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.coverAccent(trip.coverId);
    return Semantics(
      button: true,
      label: 'Open ${trip.title}, ${trip.city}, ${trip.country}',
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Hero(
                    tag: 'trip-cover-${trip.id}',
                    child: SizedBox(
                      width: 72,
                      height: 80,
                      child: TripPhoto(
                        seed: trip.coverId,
                        child: const SizedBox(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${trip.city}, ${trip.country}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        trip.datesLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 8),
                      ProgressLine(
                        value: trip.packingProgress,
                        color: accent,
                        height: 4,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    tooltip: 'Trip actions',
                    onSelected: (action) {
                      if (action == 'edit') onEdit?.call();
                      if (action == 'delete') onDelete?.call();
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                    ],
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
