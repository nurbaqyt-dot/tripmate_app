import 'package:flutter/material.dart';

import '../../../core/models/cover_preset.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/country_row.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/trip_photo.dart';
import '../../places/domain/place.dart';
import '../domain/packing_item.dart';
import '../domain/trip.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({
    required this.trip,
    this.heroTag,
    this.onBack,
    this.onTripUpdated,
    this.showBackButton = true,
    super.key,
  });

  final Trip trip;
  final String? heroTag;
  final VoidCallback? onBack;
  final ValueChanged<Trip>? onTripUpdated;
  final bool showBackButton;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late Trip _trip;

  @override
  void initState() {
    super.initState();
    // Блок 4.3: инициализируем локальную копию выбранной поездки.
    _trip = widget.trip;
  }

  @override
  void didUpdateWidget(covariant TripDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip != widget.trip) _trip = widget.trip;
  }

  Future<void> _chooseCover() async {
    // Блок 5.5: ждём результат выбора обложки.
    final selection = await Navigator.of(
      context,
    ).pushNamed<CoverPreset>(AppRoutes.chooseCover, arguments: _trip.coverId);
    if (!mounted || selection == null) return;

    setState(() => _trip = _trip.copyWith(coverId: selection.id));
    widget.onTripUpdated?.call(_trip);
  }

  void _goBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.pop<Trip>(context, _trip);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            return SingleChildScrollView(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 28 : 20,
                      12,
                      isWide ? 28 : 20,
                      32,
                    ),
                    child: isWide
                        ? _buildWideContent(context)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHero(context, height: 300),
                              const SizedBox(height: 24),
                              _buildTripContent(context),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWideContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: _buildHero(context, height: 520)),
        const SizedBox(width: 28),
        Expanded(flex: 4, child: _buildTripContent(context)),
      ],
    );
  }

  Widget _buildHero(BuildContext context, {required double height}) {
    final image = SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: TripPhoto(
          seed: _trip.coverId,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${_trip.city}, ${_trip.country}',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: AppColors.imageForeground),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _trip.title,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(color: AppColors.imageForeground),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.imageGlass,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          _trip.datesLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppColors.imageForeground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.showBackButton)
                Positioned(
                  top: 16,
                  left: 16,
                  child: GlassButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back to trips',
                    onPressed: _goBack,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.heroTag == null) return image;
    return Hero(tag: widget.heroTag!, child: image);
  }

  Widget _buildTripContent(BuildContext context) {
    final accent = CoverPreset.fromId(_trip.coverId).accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'The details',
          actionLabel: 'Change cover',
          onAction: _chooseCover,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.nights_stay_rounded,
                label: 'Duration',
                value: _trip.durationLabel,
                accent: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Budget',
                value: '\$${_trip.budget.toStringAsFixed(0)}',
                accent: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Packing list'),
        const SizedBox(height: 10),
        _ChecklistPreview(items: _trip.packingItems, accent: accent),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Places'),
        const SizedBox(height: 10),
        _PlacesPreview(places: _trip.places),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Icon(Icons.wb_sunny_rounded, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weather',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'A forecast for ${_trip.city} will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 14),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 2),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(value, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

class _ChecklistPreview extends StatelessWidget {
  const _ChecklistPreview({required this.items, required this.accent});

  final List<PackingItem> items;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final sortedItems = [...items]
      ..sort((first, second) => first.position.compareTo(second.position));
    final packedCount = sortedItems.where((item) => item.isDone).length;
    final progress = sortedItems.isEmpty
        ? 0.0
        : packedCount / sortedItems.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          if (sortedItems.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No items yet',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          else
            for (final item in sortedItems)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: item.isDone ? accent : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: item.isDone ? accent : AppColors.textMuted,
                          width: 1.5,
                        ),
                      ),
                      child: item.isDone
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.imageForeground,
                              size: 15,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          decoration: item.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: Theme.of(context).dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$packedCount of ${sortedItems.length} packed',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlacesPreview extends StatelessWidget {
  const _PlacesPreview({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          if (places.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No saved places yet',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          else
            for (final place in places)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: CountryRow(
                  place: place,
                  showFavorite: false,
                  onTap: null,
                  onFavorite: null,
                ),
              ),
        ],
      ),
    );
  }
}
