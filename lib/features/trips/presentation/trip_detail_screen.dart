import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/cover_preset.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../core/widgets/country_row.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/progress_ring.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/segmented_tabs.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/trip_photo.dart';
import '../../places/domain/place.dart';
import '../domain/packing_item.dart';
import '../domain/trip.dart';
import 'trips_provider.dart';
import '../../weather/presentation/trip_weather_card.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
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
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen> {
  late Trip _trip;
  int _selectedTab = 0;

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
    final trips = ref.read(tripsStateProvider);
    final navigator = Navigator.of(context);
    final selection = await navigator.pushNamed<CoverPreset>(
      AppRoutes.chooseCover,
      arguments: _trip.coverId,
    );
    if (!mounted || selection == null) return;

    setState(() => _trip = _trip.copyWith(coverId: selection.id));
    _saveTripUpdate(trips);
  }

  void _goBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.pop<Trip>(context, _trip);
  }

  void _updatePackingItems(List<PackingItem> items) {
    if (!mounted) return;
    setState(() => _trip = _trip.copyWith(packingItems: items));
    _saveTripUpdate();
  }

  void _saveTripUpdate([TripsProvider? trips]) {
    if (widget.onTripUpdated != null) {
      widget.onTripUpdated!(_trip);
    } else if (trips != null) {
      trips.updateTrip(_trip);
    } else {
      ref.read(tripsStateProvider).updateTrip(_trip);
    }
  }

  Future<void> _deleteTrip() async {
    final trips = ref.read(tripsStateProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('“${_trip.title}” and its checklist will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete trip'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    final deletedTrip = _trip;
    final deleteWrite = trips.deleteTrip(deletedTrip.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${deletedTrip.title} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => trips.addTrip(deletedTrip),
        ),
      ),
    );
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      navigator.pop();
    }
    await deleteWrite;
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
              Positioned(
                top: 16,
                right: 16,
                child: GlassButton(
                  icon: Icons.delete_outline_rounded,
                  tooltip: 'Delete trip',
                  onPressed: _deleteTrip,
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
          title: 'Trip plan',
          actionLabel: 'Change cover',
          onAction: _chooseCover,
        ),
        const SizedBox(height: 10),
        SegmentedTabs(
          labels: const [
            'Overview',
            'Checklist',
            'Places',
            'Weather',
            'Documents',
          ],
          selectedIndex: _selectedTab,
          onChanged: (index) {
            if (index == 4) {
              Navigator.pushNamed(
                context,
                AppRoutes.documents,
                arguments: _trip,
              );
              return;
            }
            setState(() => _selectedTab = index);
          },
        ),
        const SizedBox(height: 16),
        switch (_selectedTab) {
          0 => _buildOverview(context, accent),
          1 => _ChecklistEditor(
            items: _trip.packingItems,
            accent: accent,
            onChanged: _updatePackingItems,
          ),
          2 => _buildPlaces(context),
          3 => TripWeatherCard(city: _trip.city, country: _trip.country),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }

  Widget _buildOverview(BuildContext context, Color accent) {
    final currency = ref.watch(settingsStateProvider).currency;
    final packed = _trip.packingItems.where((item) => item.isDone).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.nights_stay_rounded,
                label: 'Duration',
                value: _trip.durationLabel,
                accent: accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                icon: Icons.account_balance_wallet_rounded,
                label: 'Budget',
                value:
                    '${_currencySymbol(currency)}${_trip.budget.toStringAsFixed(0)}',
                accent: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              ProgressRing(value: _trip.packingProgress, color: accent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Packing progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$packed of ${_trip.packingItems.length} items packed',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Dates', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.calendar_month_rounded, color: accent),
          title: Text(_trip.datesLabel),
          subtitle: Text(_trip.durationLabel),
        ),
        const SizedBox(height: 8),
        Text('Note', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Text(
            _trip.note?.trim().isNotEmpty == true
                ? _trip.note!
                : 'Add a note when you edit this trip.',
          ),
        ),
      ],
    );
  }

  String _currencySymbol(String currency) => switch (currency) {
    'EUR' => '€',
    'KZT' => '₸',
    _ => '\$',
  };

  Widget _buildPlaces(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _PlacesPreview(places: _trip.places),
      const SizedBox(height: 12),
      AppButton(
        label: 'Explore places',
        style: AppButtonStyle.secondary,
        icon: Icons.travel_explore_rounded,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.explore),
      ),
    ],
  );
}

class _ChecklistEditor extends StatelessWidget {
  const _ChecklistEditor({
    required this.items,
    required this.accent,
    required this.onChanged,
  });

  final List<PackingItem> items;
  final Color accent;
  final ValueChanged<List<PackingItem>> onChanged;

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
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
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
              for (final category in PackingCategory.values)
                _buildCategory(context, category, sortedItems),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _addItem(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add item'),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ProgressLine(value: progress, color: accent),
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
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    PackingCategory category,
    List<PackingItem> sortedItems,
  ) {
    final categoryItems = sortedItems
        .where((item) => item.category == category)
        .toList();
    final done = categoryItems.where((item) => item.isDone).length;
    final title = switch (category) {
      PackingCategory.documents => 'Documents',
      PackingCategory.clothing => 'Clothes',
      PackingCategory.electronics => 'Electronics',
      PackingCategory.toiletries => 'Toiletries',
      PackingCategory.other => 'Other',
    };

    return ExpansionTile(
      key: PageStorageKey<String>('packing-category-${category.name}'),
      initiallyExpanded: categoryItems.isNotEmpty,
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      title: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text(
            '$done/${categoryItems.length}',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
      children: [
        if (categoryItems.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No items in this group',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: categoryItems.length,
            onReorderItem: (oldIndex, newIndex) {
              final reordered = [...categoryItems];
              final moved = reordered.removeAt(oldIndex);
              reordered.insert(newIndex, moved);
              final nextItems = [...sortedItems];
              final categoryPositions = <int>[];
              for (var index = 0; index < nextItems.length; index++) {
                if (nextItems[index].category == category) {
                  categoryPositions.add(index);
                }
              }
              for (var index = 0; index < categoryPositions.length; index++) {
                nextItems[categoryPositions[index]] = reordered[index];
              }
              onChanged([
                for (var index = 0; index < nextItems.length; index++)
                  nextItems[index].copyWith(position: index),
              ]);
            },
            itemBuilder: (context, index) {
              final item = categoryItems[index];
              return Row(
                key: ValueKey<String>(item.id),
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.drag_handle_rounded, size: 20),
                    ),
                  ),
                  Checkbox(
                    value: item.isDone,
                    activeColor: accent,
                    onChanged: (value) {
                      HapticFeedback.selectionClick();
                      onChanged(
                        items
                            .map(
                              (current) => current.id == item.id
                                  ? current.copyWith(isDone: value ?? false)
                                  : current,
                            )
                            .toList(),
                      );
                    },
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _editItem(context, item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          item.title,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                decoration: item.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit ${item.title}',
                    onPressed: () => _editItem(context, item),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    tooltip: 'Remove ${item.title}',
                    onPressed: () => _removeItem(context, item),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final draft = await _askForNewItem(context);
    if (!context.mounted || draft == null) return;
    const uuid = Uuid();
    final nextPosition = items.isEmpty
        ? 0
        : items.map((item) => item.position).reduce((a, b) => a > b ? a : b) +
              1;
    onChanged([
      ...items,
      PackingItem(
        id: uuid.v4(),
        title: draft.$1,
        category: draft.$2,
        isDone: false,
        position: nextPosition,
      ),
    ]);
  }

  Future<(String, PackingCategory)?> _askForNewItem(BuildContext context) =>
      showDialog<(String, PackingCategory)>(
        context: context,
        builder: (_) => const _AddChecklistItemDialog(),
      );

  Future<void> _editItem(BuildContext context, PackingItem item) async {
    final title = await _askForTitle(
      context,
      title: 'Edit checklist item',
      initialValue: item.title,
    );
    if (!context.mounted || title == null) return;
    onChanged(
      items
          .map(
            (current) => current.id == item.id
                ? current.copyWith(title: title)
                : current,
          )
          .toList(),
    );
  }

  Future<void> _removeItem(BuildContext context, PackingItem item) async {
    onChanged(items.where((current) => current.id != item.id).toList());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => onChanged([...items, item]),
        ),
      ),
    );
  }

  Future<String?> _askForTitle(
    BuildContext context, {
    required String title,
    String initialValue = '',
  }) => showDialog<String>(
    context: context,
    builder: (_) =>
        _EditChecklistItemDialog(title: title, initialValue: initialValue),
  );
}

class _AddChecklistItemDialog extends StatefulWidget {
  const _AddChecklistItemDialog();

  @override
  State<_AddChecklistItemDialog> createState() =>
      _AddChecklistItemDialogState();
}

class _AddChecklistItemDialogState extends State<_AddChecklistItemDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  PackingCategory _category = PackingCategory.other;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add checklist item'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Item name'),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter an item name' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<PackingCategory>(
            key: ValueKey<PackingCategory>(_category),
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: PackingCategory.values
                .map(
                  (category) => DropdownMenuItem<PackingCategory>(
                    value: category,
                    child: Text(_packingCategoryLabel(category)),
                  ),
                )
                .toList(),
            onChanged: (category) {
              if (category != null) setState(() => _category = category);
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.pop(context, (_controller.text.trim(), _category));
          }
        },
        child: const Text('Add item'),
      ),
    ],
  );
}

class _EditChecklistItemDialog extends StatefulWidget {
  const _EditChecklistItemDialog({
    required this.title,
    required this.initialValue,
  });

  final String title;
  final String initialValue;

  @override
  State<_EditChecklistItemDialog> createState() =>
      _EditChecklistItemDialogState();
}

class _EditChecklistItemDialogState extends State<_EditChecklistItemDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Item name'),
        validator: (value) =>
            (value ?? '').trim().isEmpty ? 'Enter an item name' : null,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            Navigator.pop(context, _controller.text.trim());
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}

String _packingCategoryLabel(PackingCategory category) => switch (category) {
  PackingCategory.clothing => 'Clothes',
  PackingCategory.documents => 'Documents',
  PackingCategory.electronics => 'Electronics',
  PackingCategory.toiletries => 'Toiletries',
  PackingCategory.other => 'Other',
};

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
