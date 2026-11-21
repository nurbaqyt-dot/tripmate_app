import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/state/load_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/load_state_view.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/next_up_card.dart';
import '../../../core/widgets/segmented_tabs.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/trip_row.dart';
import '../../../core/widgets/cascade_reveal.dart';
import '../domain/trip.dart';
import 'trip_detail_screen.dart';

class TripHomeScreen extends ConsumerStatefulWidget {
  const TripHomeScreen({super.key});

  @override
  ConsumerState<TripHomeScreen> createState() => _TripHomeScreenState();
}

class _TripHomeScreenState extends ConsumerState<TripHomeScreen> {
  String? _selectedTripId;
  int _filterIndex = 0;
  int _sortIndex = 0;
  bool _searchExpanded = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Trip? _selectedTripFrom(List<Trip> trips) {
    for (final trip in trips) {
      if (trip.id == _selectedTripId) return trip;
    }
    return null;
  }

  List<Trip> get _trips => ref.read(tripsStateProvider).trips;

  // Блок 4.3: фильтруем и сортируем коллекцию перед показом.
  List<Trip> get _upcomingTrips {
    final trips = _trips.where((trip) => trip.isUpcoming).toList();
    trips.sort((first, second) => first.startDate.compareTo(second.startDate));
    return trips;
  }

  List<Trip> get _visibleTrips {
    final query = _searchController.text.trim().toLowerCase();
    final trips = _trips.where((trip) {
      final matchesFilter = switch (_filterIndex) {
        1 => trip.isUpcoming,
        2 => !trip.isUpcoming,
        _ => true,
      };
      final matchesQuery =
          query.isEmpty ||
          '${trip.title} ${trip.city} ${trip.country}'.toLowerCase().contains(
            query,
          );
      return matchesFilter && matchesQuery;
    }).toList();
    switch (_sortIndex) {
      case 1:
        trips.sort(
          (first, second) =>
              first.title.toLowerCase().compareTo(second.title.toLowerCase()),
        );
        break;
      case 2:
        trips.sort(
          (first, second) =>
              second.packingProgress.compareTo(first.packingProgress),
        );
        break;
      default:
        trips.sort(
          (first, second) => first.startDate.compareTo(second.startDate),
        );
        break;
    }
    return trips;
  }

  Trip? get _nextTrip {
    final trips = _upcomingTrips;
    return trips.isEmpty ? null : trips.first;
  }

  // Блок 4.4: группируем поездки по месяцу начала.
  Map<String, List<Trip>> get _tripsByMonth {
    final groupedTrips = <String, List<Trip>>{};
    for (final trip in _visibleTrips) {
      groupedTrips.putIfAbsent(trip.monthLabel, () => []).add(trip);
    }
    return groupedTrips;
  }

  void _updateTrip(Trip updatedTrip) {
    ref.read(tripsStateProvider).updateTrip(updatedTrip);
  }

  Future<void> _openTrip(Trip trip, {String? heroTag}) async {
    if (MediaQuery.sizeOf(context).width > 840) {
      setState(() => _selectedTripId = trip.id);
      return;
    }

    // Блок 5.3: передаём Trip и Hero tag в именованный маршрут.
    final navigator = Navigator.of(context);
    await navigator.pushNamed<Trip>(
      AppRoutes.tripDetails,
      arguments: TripDetailsArguments(trip: trip, heroTag: heroTag),
    );
  }

  void _closeTrip() {
    setState(() => _selectedTripId = null);
  }

  Future<void> _createTrip() async {
    // Блок 5.2: форма возвращает модель по именованному маршруту.
    final trips = ref.read(tripsStateProvider);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final trip = await navigator.pushNamed<Trip>(AppRoutes.newTrip);
    if (!mounted || trip == null) return;
    await trips.addTrip(trip);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('${trip.title} added to your trips')),
    );
  }

  Future<void> _editTrip(Trip trip) async {
    final trips = ref.read(tripsStateProvider);
    final navigator = Navigator.of(context);
    final updated = await navigator.pushNamed<Trip>(
      AppRoutes.newTrip,
      arguments: trip,
    );
    if (!mounted || updated == null) return;
    await trips.updateTrip(updated);
  }

  Future<void> _deleteTrip(Trip trip) async {
    final trips = ref.read(tripsStateProvider);
    final messenger = ScaffoldMessenger.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('“${trip.title}” and its checklist will be removed.'),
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
    final deletion = trips.deleteTrip(trip.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${trip.title} deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => trips.addTrip(trip),
        ),
      ),
    );
    if (!mounted) return;
    await deletion;
  }

  void _showTripActions(Trip trip) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: AppSheet(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit trip'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _editTrip(trip);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Delete trip'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _deleteTrip(trip);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Блок 3.1: выбираем компоновку по доступной ширине.
    final tripsProvider = ref.watch(tripsStateProvider);
    final selectedTrip = _selectedTripFrom(tripsProvider.trips);
    return AdaptiveScaffold(
      selectedIndex: 0,
      onDestinationSelected: (index) => navigateToMainSection(context, index),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 840) {
            return SafeArea(
              child: Row(
                children: [
                  SizedBox(
                    width: math.min(440, constraints.maxWidth * 0.42),
                    child: _buildTripList(context),
                  ),
                  VerticalDivider(
                    width: 1,
                    color: Theme.of(context).dividerColor,
                  ),
                  Expanded(
                    child: selectedTrip == null
                        ? _buildWideWelcome(context)
                        : TripDetailScreen(
                            trip: selectedTrip,
                            showBackButton: true,
                            onBack: _closeTrip,
                            onTripUpdated: _updateTrip,
                          ),
                  ),
                ],
              ),
            );
          }

          if (selectedTrip != null) {
            return TripDetailScreen(
              trip: selectedTrip,
              onTripUpdated: _updateTrip,
              onBack: _closeTrip,
            );
          }

          return SafeArea(child: _buildTripList(context));
        },
      ),
    );
  }

  Widget _buildTripList(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
        final tripsProvider = ref.watch(tripsStateProvider);
        final nextTrip = _nextTrip;
        final tripGroups = _tripsByMonth.entries.toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: RefreshIndicator(
              onRefresh: tripsProvider.loadTrips,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar.large(
                    pinned: true,
                    automaticallyImplyLeading: false,
                    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                    surfaceTintColor: Colors.transparent,
                    title: Text(
                      'Trips',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    actions: [
                      IconButton(
                        onPressed: () {
                          final trip = _nextTrip;
                          Navigator.pushNamed(
                            context,
                            AppRoutes.weather,
                            arguments: WeatherScreenArguments(
                              city:
                                  trip?.city ??
                                  ref.read(settingsStateProvider).lastCity,
                              country: trip?.country ?? '',
                            ),
                          );
                        },
                        tooltip: 'Weather forecast',
                        icon: const Icon(Icons.wb_cloudy_rounded),
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.streamsLab),
                        tooltip: 'Streams lab · BLoC and Cubit',
                        icon: const Icon(Icons.account_tree_rounded),
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.explore),
                        tooltip: 'Explore countries',
                        icon: const Icon(Icons.travel_explore_rounded),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: IconButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.profile),
                          tooltip: 'Profile and settings',
                          icon: _buildAvatar(context),
                        ),
                      ),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        isTablet ? 24 : 20,
                        8,
                        isTablet ? 24 : 20,
                        32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (tripsProvider.state == LoadState.loading)
                            const SizedBox(
                              height: 280,
                              child: LoadStateView(
                                state: LoadState.loading,
                                title: 'Loading your trips',
                                message: 'Getting your plans ready…',
                              ),
                            )
                          else if (tripsProvider.state == LoadState.error)
                            SizedBox(
                              height: 280,
                              child: LoadStateView(
                                state: LoadState.error,
                                title: 'Couldn’t load your trips.',
                                message: tripsProvider.errorMessage ?? 'Your saved trips could not be opened. Try again.',
                                onRetry: tripsProvider.loadTrips,
                              ),
                            )
                          else ...[
                            _buildHeader(context),
                            if (nextTrip != null) ...[
                              const SizedBox(height: 18),
                              NextUpCard(
                                trip: nextTrip,
                                onTap: () => _openTrip(nextTrip),
                              ),
                            ],
                            const SizedBox(height: 28),
                            SectionTitle(
                              title: 'Your trips',
                              actionLabel: 'New trip',
                              onAction: _createTrip,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: SegmentedTabs(
                                    labels: const ['All', 'Upcoming', 'Past'],
                                    selectedIndex: _filterIndex,
                                    onChanged: (index) =>
                                        setState(() => _filterIndex = index),
                                  ),
                                ),
                                PopupMenuButton<int>(
                                  tooltip: 'Sort trips',
                                  initialValue: _sortIndex,
                                  onSelected: (value) =>
                                      setState(() => _sortIndex = value),
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 0,
                                      child: Text('Sort by date'),
                                    ),
                                    PopupMenuItem(
                                      value: 1,
                                      child: Text('Sort by name'),
                                    ),
                                    PopupMenuItem(
                                      value: 2,
                                      child: Text('Sort by packed'),
                                    ),
                                  ],
                                  icon: const Icon(Icons.sort_rounded),
                                ),
                                IconButton(
                                  tooltip: _searchExpanded
                                      ? 'Close search'
                                      : 'Search trips',
                                  onPressed: () => setState(() {
                                    _searchExpanded = !_searchExpanded;
                                    if (!_searchExpanded)
                                      _searchController.clear();
                                  }),
                                  icon: Icon(
                                    _searchExpanded
                                        ? Icons.close_rounded
                                        : Icons.search_rounded,
                                  ),
                                ),
                              ],
                            ),
                            if (_searchExpanded) ...[
                              const SizedBox(height: 8),
                              TextField(
                                controller: _searchController,
                                autofocus: true,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  hintText: 'Search trips',
                                  prefixIcon: Icon(Icons.search_rounded),
                                ),
                              ),
                            ],
                            if (tripGroups.isEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: LoadStateView(
                                  state: LoadState.empty,
                                  title: 'No trips yet',
                                  message: 'Start with a place you’ve always wanted to see.',
                                  action: TextButton.icon(
                                    onPressed: _createTrip,
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Plan a trip'),
                                  ),
                                ),
                              ),
                            for (final group in tripGroups) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 12,
                                  bottom: 10,
                                ),
                                child: Text(
                                  group.key,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                              _buildMonthTrips(
                                context,
                                group.value,
                                isTablet: isTablet,
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final name = ref.watch(userStateProvider).user.name;
    return Text(
      'Good morning, $name',
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(
          'A',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }

  Widget _buildMonthTrips(
    BuildContext context,
    List<Trip> trips, {
    required bool isTablet,
  }) {
    if (!isTablet) {
      // Блок 3.3: динамический список поездок по месяцу.
      return ListView.builder(
        itemCount: trips.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          final trip = trips[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CascadeReveal(
              index: index,
              child: TripRow(
                trip: trip,
                onTap: () => _openTrip(trip, heroTag: 'trip-cover-${trip.id}'),
                onEdit: () => _editTrip(trip),
                onDelete: () => _deleteTrip(trip),
                onLongPress: () => _showTripActions(trip),
              ),
            ),
          );
        },
      );
    }

    return GridView.builder(
      itemCount: trips.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        mainAxisExtent: 112,
        crossAxisSpacing: 12,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final trip = trips[index];
        return CascadeReveal(
          index: index,
          child: TripRow(
            trip: trip,
            onTap: () => _openTrip(trip, heroTag: 'trip-cover-${trip.id}'),
            onEdit: () => _editTrip(trip),
            onDelete: () => _deleteTrip(trip),
            onLongPress: () => _showTripActions(trip),
          ),
        );
      },
    );
  }

  Widget _buildWideWelcome(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.brandTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  color: AppColors.brand,
                  size: 38,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Your next chapter is out there.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a trip to see its dates, budget and checklist.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
