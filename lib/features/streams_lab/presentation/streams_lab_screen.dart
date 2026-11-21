import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/widgets/section_title.dart';
import '../../../features/places/domain/place.dart';
import '../../../features/places/presentation/bloc/places_bloc.dart';
import '../../../features/places/presentation/bloc/places_event.dart';
import '../../../features/places/presentation/bloc/places_state.dart';
import '../../../features/weather/domain/weather_forecast.dart';
import '../../../features/weather/presentation/cubit/weather_cubit.dart';
import '../../../features/weather/presentation/cubit/weather_cubit_state.dart';
import '../../../features/weather/presentation/weather_icons.dart';

class StreamsLabScreen extends ConsumerStatefulWidget {
  const StreamsLabScreen({super.key});

  @override
  ConsumerState<StreamsLabScreen> createState() => _StreamsLabScreenState();
}

class _StreamsLabScreenState extends ConsumerState<StreamsLabScreen> {
  static const List<String> _regions = [
    'All',
    'Europe',
    'Asia',
    'Africa',
    'Americas',
    'Oceania',
  ];

  final TextEditingController _weatherCityController = TextEditingController();
  Timer? _queryDebounce;
  bool _weatherCityInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_weatherCityInitialized) return;
    _weatherCityInitialized = true;
    final savedCity = ref.read(settingsStateProvider).lastCity;
    _weatherCityController.text = savedCity.isEmpty
        ? 'Tokyo, Japan'
        : savedCity;
  }

  @override
  void dispose() {
    _queryDebounce?.cancel();
    _weatherCityController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _queryDebounce?.cancel();
    _queryDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<PlacesBloc>().add(PlacesQueryChanged(query));
    });
  }

  void _loadWeather() {
    FocusScope.of(context).unfocus();
    context.read<WeatherCubit>().loadCity(_weatherCityController.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Streams lab'),
        leading: IconButton(
          tooltip: 'Back to trips',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Events in, states out',
                  style: theme.textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'BLoC receives named events and emits states. Cubit keeps the same stream-based UI but exposes direct methods.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                const SectionTitle(title: 'PlacesBloc · Events'),
                const SizedBox(height: 10),
                _PlacesLabCard(
                  regions: _regions,
                  onQueryChanged: _onQueryChanged,
                ),
                const SizedBox(height: 24),
                const SectionTitle(title: 'WeatherCubit · Methods'),
                const SizedBox(height: 10),
                _WeatherLabCard(
                  controller: _weatherCityController,
                  onLoad: _loadWeather,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlacesLabCard extends StatelessWidget {
  const _PlacesLabCard({required this.regions, required this.onQueryChanged});

  final List<String> regions;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: BlocBuilder<PlacesBloc, PlacesState>(
        builder: (context, state) {
          final selectedRegion = _stateRegion(state);
          final query = _stateQuery(state);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Type a country or choose a region.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh places',
                    onPressed: () =>
                        context.read<PlacesBloc>().add(const PlacesRefreshed()),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search countries',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  filled: true,
                  fillColor: colors.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: regions
                    .map(
                      (region) => FilterChip(
                        label: Text(region),
                        selected: selectedRegion == region,
                        showCheckmark: false,
                        onSelected: (_) => context.read<PlacesBloc>().add(
                          PlacesRegionSelected(region),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              _PlacesResult(state: state, query: query),
            ],
          );
        },
      ),
    );
  }
}

class _PlacesResult extends StatelessWidget {
  const _PlacesResult({required this.state, required this.query});

  final PlacesState state;
  final String query;

  @override
  Widget build(BuildContext context) {
    if (state is PlacesInitial || state is PlacesLoading) {
      return const _StatePanel(
        icon: null,
        title: 'Loading places',
        message: 'The BLoC is fetching matching destinations…',
        isLoading: true,
      );
    }
    if (state is PlacesError) {
      final error = state as PlacesError;
      return _StatePanel(
        icon: Icons.cloud_off_rounded,
        title: 'Couldn’t load places',
        message: error.message,
        debugDetails: error.debugDetails,
        action: TextButton.icon(
          onPressed: () =>
              context.read<PlacesBloc>().add(const PlacesRefreshed()),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      );
    }
    if (state is PlacesEmpty) {
      return _StatePanel(
        icon: Icons.travel_explore_rounded,
        title: 'No places found',
        message: query.isEmpty
            ? 'There are no countries for this region.'
            : 'Try another country name or select a different region.',
      );
    }

    final loaded = state as PlacesLoaded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (loaded.usingSampleData) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Sample data from the existing Places API service.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          '${loaded.places.length} ${loaded.places.length == 1 ? 'place' : 'places'} · ${loaded.region}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: loaded.places.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                _PlaceResultRow(place: loaded.places[index]),
          ),
        ),
      ],
    );
  }
}

class _PlaceResultRow extends StatelessWidget {
  const _PlaceResultRow({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: const Icon(Icons.public_rounded),
      ),
      title: Text(place.name),
      subtitle: Text(
        '${place.capital ?? 'Capital not listed'} · ${place.region}',
      ),
    );
  }
}

class _WeatherLabCard extends StatelessWidget {
  const _WeatherLabCard({required this.controller, required this.onLoad});

  final TextEditingController controller;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => onLoad(),
                  decoration: InputDecoration(
                    labelText: 'City',
                    hintText: 'Tokyo, Japan',
                    prefixIcon: const Icon(Icons.location_city_rounded),
                    isDense: true,
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: onLoad,
                icon: const Icon(Icons.cloud_download_outlined),
                label: const Text('Load'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BlocBuilder<WeatherCubit, WeatherCubitState>(
            builder: (context, state) => _WeatherResult(state: state),
          ),
        ],
      ),
    );
  }
}

class _WeatherResult extends StatelessWidget {
  const _WeatherResult({required this.state});

  final WeatherCubitState state;

  @override
  Widget build(BuildContext context) {
    if (state is WeatherCubitInitial) {
      return const _StatePanel(
        icon: Icons.wb_cloudy_rounded,
        title: 'Ready for a city',
        message: 'Call loadCity() to ask the Cubit for a forecast.',
      );
    }
    if (state is WeatherCubitLoading) {
      return _StatePanel(
        icon: null,
        title: 'Loading weather',
        message:
            'Getting the forecast for ${(state as WeatherCubitLoading).city}…',
        isLoading: true,
      );
    }
    if (state is WeatherCubitEmpty) {
      return const _StatePanel(
        icon: Icons.location_searching_rounded,
        title: 'Enter a city',
        message: 'The Cubit emits an empty state when the input is blank.',
      );
    }
    if (state is WeatherCubitError) {
      final error = state as WeatherCubitError;
      return _StatePanel(
        icon: Icons.cloud_off_rounded,
        title: 'Couldn’t load weather',
        message: error.message,
        debugDetails: error.debugDetails,
        action: TextButton.icon(
          onPressed: context.read<WeatherCubit>().retry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      );
    }

    return _WeatherForecastSummary(
      forecast: (state as WeatherCubitLoaded).forecast,
    );
  }
}

class _WeatherForecastSummary extends StatelessWidget {
  const _WeatherForecastSummary({required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              weatherIcon(forecast.weatherCode),
              color: Theme.of(context).colorScheme.primary,
              size: 34,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    forecast.locationLabel,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    weatherDescription(forecast.weatherCode),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Text(
              '${forecast.temperatureC.round()}°',
              style: theme.textTheme.headlineLarge,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Pressure ${forecast.pressureHpa.round()} hPa  ·  Wind ${forecast.windSpeedKmh.round()} km/h  ·  Rain ${forecast.precipitationMm.toStringAsFixed(1)} mm',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        for (final day in forecast.days) _WeatherDayLine(day: day),
      ],
    );
  }
}

class _WeatherDayLine extends StatelessWidget {
  const _WeatherDayLine({required this.day});

  final WeatherDay day;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(day.date);
    final label = date == null
        ? day.date
        : MaterialLocalizations.of(context).formatMediumDate(date);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Icon(weatherIcon(day.weatherCode), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              weatherDescription(day.weatherCode),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            '${day.highC.round()}° / ${day.lowC.round()}°',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}

class _StatePanel extends StatelessWidget {
  const _StatePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.isLoading = false,
    this.debugDetails,
    this.action,
  });

  final IconData? icon;
  final String title;
  final String message;
  final bool isLoading;
  final String? debugDetails;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isLoading)
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.primary,
              ),
            )
          else
            Icon(icon ?? Icons.info_outline_rounded, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 3),
                Text(message, style: Theme.of(context).textTheme.bodyMedium),
                if (kDebugMode && debugDetails != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    debugDetails!,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
                if (action != null) ...[const SizedBox(height: 4), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
  color: Theme.of(context).colorScheme.surface,
  borderRadius: BorderRadius.circular(24),
  border: Border.all(color: Theme.of(context).dividerColor),
);

String _stateRegion(PlacesState state) => switch (state) {
  PlacesLoading(:final region) => region,
  PlacesLoaded(:final region) => region,
  PlacesEmpty(:final region) => region,
  PlacesError(:final region) => region,
  PlacesInitial() => 'All',
};

String _stateQuery(PlacesState state) => switch (state) {
  PlacesLoading(:final query) => query,
  PlacesLoaded(:final query) => query,
  PlacesEmpty(:final query) => query,
  PlacesError(:final query) => query,
  PlacesInitial() => '',
};
