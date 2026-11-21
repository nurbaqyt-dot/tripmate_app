import 'package:flutter/material.dart';

import '../../features/trips/domain/trip.dart';
import '../theme/app_colors.dart';
import 'glass_button.dart';
import 'progress_line.dart';
import 'progress_ring.dart';
import 'trip_photo.dart';

/// Фото-карточка ближайшей поездки с названием, датами и акцентом направления.
class NextUpCard extends StatelessWidget {
  const NextUpCard({required this.trip, required this.onTap, super.key});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = trip.title;
    final coverId = trip.coverId;
    return Semantics(
      button: true,
      label: 'Open $title trip',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 248,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: TripPhoto(
                seed: coverId,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.imagePill,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: AppColors.imageGlassBorder,
                              ),
                            ),
                            child: Text(
                              'Up next',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: AppColors.imageForeground),
                            ),
                          ),
                          const Spacer(),
                          ProgressRing(
                            value: trip.packingProgress,
                            color: AppColors.coverAccent(coverId),
                            textColor: AppColors.imageForeground,
                            trackColor: AppColors.imageProgressTrack,
                            size: 42,
                            strokeWidth: 3,
                          ),
                          const SizedBox(width: 8),
                          GlassButton(
                            icon: Icons.arrow_outward_rounded,
                            tooltip: 'Open trip',
                            onPressed: onTap,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(color: AppColors.imageForeground),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${trip.city}, ${trip.country}  ·  ${trip.datesLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.imageForeground),
                          ),
                          const SizedBox(height: 14),
                          ProgressLine(
                            value: trip.packingProgress,
                            color: AppColors.coverAccent(coverId),
                            backgroundColor: AppColors.imageProgressTrack,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
