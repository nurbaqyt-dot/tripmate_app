import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/state/load_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/load_state_view.dart';
import '../../../core/widgets/next_up_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/trip_row.dart';
import '../../auth/presentation/user_provider.dart';
import '../../profile/presentation/settings_provider.dart';
import '../domain/trip.dart';
import 'trips_provider.dart';
import 'trip_detail_screen.dart';

class TripHomeScreen extends StatefulWidget {
  const TripHomeScreen({super.key});

  @override
  State<TripHomeScreen> createState() => _TripHomeScreenState();
}

class _TripHomeScreenState extends State<TripHomeScreen> {
  String? _selectedTripId;

  Trip? _selectedTripFrom(List<Trip> trips) {
    for (final trip in trips) {
      if (trip.id == _selectedTripId) return trip;
    }
    return null;
  }

  List<Trip> get _trips => context.read<TripsProvider>().trips;

  // Блок 4.3: фильтруем и сортируем коллекцию перед показом.
  List<Trip> get _upcomingTrips {
    final trips = _trips.where((trip) => trip.isUpcoming).toList();
    trips.sort((first, second) => first.startDate.compareTo(second.startDate));
    return trips;
  }

  Trip? get _nextTrip {
    final trips = _upcomingTrips;
    return trips.isEmpty ? null : trips.first;
  }

  // Блок 4.4: группируем поездки по месяцу начала.
  Map<String, List<Trip>> get _tripsByMonth {
    final groupedTrips = <String, List<Trip>>{};
    for (final trip in _upcomingTrips) {
      groupedTrips.putIfAbsent(trip.monthLabel, () => []).add(trip);
    }
    return groupedTrips;
  }

  void _updateTrip(Trip updatedTrip) {
    context.read<TripsProvider>().updateTrip(updatedTrip);
  }

  Future<void> _openTrip(Trip trip, {String? heroTag}) async {
    if (MediaQuery.sizeOf(context).width > 840) {
      setState(() => _selectedTripId = trip.id);
      return;
    }

    // Блок 5.3: передаём Trip и Hero tag в именованный маршрут.
    await Navigator.of(context).pushNamed<Trip>(
      AppRoutes.tripDetails,
      arguments: TripDetailsArguments(trip: trip, heroTag: heroTag),
    );
  }

  void _closeTrip() {
    setState(() => _selectedTripId = null);
  }

  Future<void> _createTrip() async {
    // Блок 5.2: форма возвращает модель по именованному маршруту.
    final trip = await Navigator.of(context).pushNamed<Trip>(AppRoutes.newTrip);
    if (!mounted || trip == null) return;
    await context.read<TripsProvider>().addTrip(trip);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${trip.title} added to your trips')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Блок 3.1: выбираем компоновку по доступной ширине.
    final tripsProvider = context.watch<TripsProvider>();
    final selectedTrip = _selectedTripFrom(tripsProvider.trips);
    return Scaffold(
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
        final tripsProvider = context.watch<TripsProvider>();
        final nextTrip = _nextTrip;
        final tripGroups = _tripsByMonth.entries.toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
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
                                context.read<SettingsProvider>().lastCity,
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
                          if (tripGroups.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: LoadStateView(
                                state: LoadState.empty,
                                title: 'No trips yet',
                                message: 'Start with a place you’ve always wanted to see.',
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
                                style: Theme.of(context).textTheme.titleMedium,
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
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final name = context.watch<UserProvider>().user.name;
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
            child: TripRow(
              trip: trip,
              onTap: () => _openTrip(trip, heroTag: 'trip-cover-${trip.id}'),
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
        return TripRow(
          trip: trip,
          onTap: () => _openTrip(trip, heroTag: 'trip-cover-${trip.id}'),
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
