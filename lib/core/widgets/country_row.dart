import 'package:flutter/material.dart';

import '../../features/places/domain/place.dart';

/// Строка страны с флагом, подписью и действием избранного.
class CountryRow extends StatelessWidget {
  const CountryRow({
    required this.place,
    this.isSaved = false,
    this.onTap,
    this.onFavorite,
    this.showFavorite = true,
    super.key,
  });

  final Place place;
  final bool isSaved;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool showFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: place.flagUrl == null
                      ? _FlagFallback(region: place.region)
                      : Image.network(
                          place.flagUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _FlagFallback(region: place.region),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${place.capital ?? 'Capital not listed'} · ${place.region}',
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (showFavorite)
                IconButton(
                  onPressed: onFavorite,
                  tooltip: isSaved ? 'Remove from saved' : 'Save country',
                  icon: AnimatedScale(
                    scale: isSaved ? 1.12 : 1,
                    duration:
                        MediaQuery.maybeOf(context)?.disableAnimations == true
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      isSaved ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isSaved
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlagFallback extends StatelessWidget {
  const _FlagFallback({required this.region});

  final String region;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.public_rounded,
        size: 24,
        color: Theme.of(context).colorScheme.primary,
        semanticLabel: '$region flag unavailable',
      ),
    );
  }
}
