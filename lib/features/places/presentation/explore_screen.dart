import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/state/load_state.dart';
import '../../../core/widgets/country_row.dart';
import '../../../core/widgets/load_state_view.dart';
import '../domain/place.dart';
import 'places_provider.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _regions = [
    'All',
    'Europe',
    'Asia',
    'Africa',
    'Americas',
    'Oceania',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showPlaceDetails(Place place) {
    final placesProvider = context.read<PlacesProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => ChangeNotifierProvider<PlacesProvider>.value(
        value: placesProvider,
        child: _PlaceDetailsSheet(place: place),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlacesProvider>();

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: RefreshIndicator(
              onRefresh: places.retry,
              child: CustomScrollView(
                slivers: [
                  SliverAppBar.large(
                    pinned: true,
                    title: Text(
                      'Explore',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    actions: [
                      IconButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.profile),
                        tooltip: 'Profile and settings',
                        icon: const Icon(Icons.person_outline_rounded),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  SliverToBoxAdapter(child: _buildFilters(context, places)),
                  FutureBuilder<List<Place>>(
                    future: places.loadFuture,
                    builder: (context, snapshot) {
                      if (places.state == LoadState.loading ||
                          snapshot.connectionState == ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                          child: SizedBox(
                            height: 260,
                            child: LoadStateView(
                              state: LoadState.loading,
                              title: 'Finding places',
                              message: 'Loading country information…',
                            ),
                          ),
                        );
                      }

                      if (places.state == LoadState.error ||
                          snapshot.hasError) {
                        return SliverToBoxAdapter(
                          child: SizedBox(
                            height: 300,
                            child: LoadStateView(
                              state: LoadState.error,
                              title: 'Couldn’t load countries.',
                              message:
                                  places.errorMessage ??
                                  'Check your connection and try again.',
                              debugDetails:
                                  places.debugDetails ??
                                  (snapshot.hasError
                                      ? snapshot.error.toString()
                                      : null),
                              onRetry: places.retry,
                            ),
                          ),
                        );
                      }

                      final visiblePlaces = places.visiblePlaces;
                      if (visiblePlaces.isEmpty) {
                        return SliverToBoxAdapter(
                          child: SizedBox(
                            height: 260,
                            child: LoadStateView(
                              state: LoadState.empty,
                              title: 'No countries found',
                              message: places.savedOnly
                                  ? 'Save a country with the star to find it here.'
                                  : 'Try another name or region.',
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        sliver: SliverList.separated(
                          itemCount: visiblePlaces.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final place = visiblePlaces[index];
                            return CountryRow(
                              place: place,
                              isSaved: places.favoriteNames.contains(
                                place.name,
                              ),
                              onTap: () => _showPlaceDetails(place),
                              onFavorite: () =>
                                  places.toggleFavorite(place.name),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context, PlacesProvider places) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: places.updateQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search countries',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (places.usingSampleData) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'Using sample data. Add your API key to search all countries.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _regions.map((region) {
              return FilterChip(
                label: Text(region),
                selected: places.region == region,
                showCheckmark: false,
                onSelected: (_) => places.selectRegion(region),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(value: false, label: Text('All')),
              ButtonSegment<bool>(value: true, label: Text('Saved')),
            ],
            selected: {places.savedOnly},
            onSelectionChanged: (selection) =>
                places.showSaved(selection.first),
          ),
        ],
      ),
    );
  }
}

class _PlaceDetailsSheet extends StatelessWidget {
  const _PlaceDetailsSheet({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlacesProvider>();
    final isSaved = provider.favoriteNames.contains(place.name);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: place.flagUrl == null
                        ? const Icon(Icons.public_rounded)
                        : Image.network(
                            place.flagUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.public_rounded),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    place.name,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => provider.toggleFavorite(place.name),
                  tooltip: isSaved ? 'Remove from saved' : 'Save country',
                  icon: Icon(
                    isSaved ? Icons.star_rounded : Icons.star_outline_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _PlaceFact(label: 'Capital', value: place.capital ?? 'Not listed'),
            _PlaceFact(label: 'Region', value: place.region),
            _PlaceFact(
              label: 'Population',
              value: place.population == null
                  ? 'Not listed'
                  : NumberFormat.decimalPattern('en_US')
                        .format(place.population),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceFact extends StatelessWidget {
  const _PlaceFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
