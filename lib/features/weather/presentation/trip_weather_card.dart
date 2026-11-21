import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/weather_failure.dart';
import '../domain/weather_forecast.dart';
import 'cubit/weather_cubit.dart';
import 'cubit/weather_cubit_state.dart';
import 'weather_icons.dart';

class TripWeatherCard extends ConsumerStatefulWidget {
  const TripWeatherCard({required this.city, required this.country, super.key});

  final String city;
  final String country;

  @override
  ConsumerState<TripWeatherCard> createState() => _TripWeatherCardState();
}

class _TripWeatherCardState extends ConsumerState<TripWeatherCard> {
  late final TextEditingController _cityController;
  String? _loadedDestination;

  @override
  void initState() {
    super.initState();
    _cityController = TextEditingController(text: widget.city);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDestinationIfNeeded();
  }

  @override
  void didUpdateWidget(covariant TripWeatherCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.city != widget.city || oldWidget.country != widget.country) {
      _cityController.text = widget.city;
      _loadedDestination = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadDestinationIfNeeded();
      });
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _loadDestinationIfNeeded() {
    final city = widget.city.trim();
    if (city.isEmpty) return;
    final key = '${city.toLowerCase()}|${widget.country.trim().toLowerCase()}';
    if (_loadedDestination == key) return;
    _loadedDestination = key;
    unawaited(_loadCity(city, widget.country));
  }

  Future<void> _loadCity(String city, String country) async {
    await context.read<WeatherCubit>().loadCity(city, country: country);
  }

  void _searchCity() {
    FocusScope.of(context).unfocus();
    final query = _cityController.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a city name first.')));
      return;
    }
    unawaited(_loadCity(query, ''));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WeatherCubit, WeatherCubitState>(
      listener: (context, state) {
        if (context.mounted &&
            state is WeatherCubitLoaded &&
            state.forecast.locationLabel.isNotEmpty) {
          ref
              .read(settingsStateProvider)
              .setLastCity(state.forecast.locationLabel);
        }
      },
      builder: (context, state) {
        final forecast = state is WeatherCubitLoaded ? state.forecast : null;
        final isLoading = state is WeatherCubitLoading;
        final error = state is WeatherCubitError ? state : null;
        final colors = Theme.of(context).colorScheme;
        final theme = Theme.of(context);

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.wb_cloudy_rounded, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Weather', style: theme.textTheme.titleMedium),
                  ),
                  if (forecast != null)
                    IconButton(
                      tooltip: 'Refresh weather',
                      onPressed: isLoading
                          ? null
                          : context.read<WeatherCubit>().retry,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchCity(),
                      decoration: InputDecoration(
                        hintText: 'Search a city',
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
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Search city',
                    onPressed: _searchCity,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isLoading
                      ? null
                      : context.read<WeatherCubit>().loadCurrentLocation,
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text('My location'),
                ),
              ),
              if (isLoading) ...[
                const SizedBox(height: 14),
                const LinearProgressIndicator(),
                if (forecast == null) ...[
                  const SizedBox(height: 16),
                  const Center(child: Text('Loading forecast…')),
                ],
              ],
              if (error != null) ...[
                const SizedBox(height: 14),
                _WeatherError(
                  message: error.message,
                  debugDetails: error.debugDetails,
                  action: error.locationAction,
                  onRetry: context.read<WeatherCubit>().retry,
                  onOpenSettings: context
                      .read<WeatherCubit>()
                      .openLocationSettings,
                ),
              ],
              if (state is WeatherCubitInitial ||
                  state is WeatherCubitEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Search for a destination or use your location to see its forecast.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (forecast != null) ...[
                const SizedBox(height: 16),
                _CurrentWeather(forecast: forecast),
                const SizedBox(height: 18),
                _WeatherMetrics(forecast: forecast),
                const SizedBox(height: 20),
                Text('7-day forecast', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (var index = 0; index < forecast.days.length; index++)
                  _ForecastDayRow(
                    day: forecast.days[index],
                    isToday: index == 0,
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CurrentWeather extends StatelessWidget {
  const _CurrentWeather({required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final onPrimary = colors.onPrimary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.primary.withValues(alpha: 0.78)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            forecast.locationLabel,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: onPrimary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            _formatCurrentTime(context, forecast.currentTime),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: onPrimary.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                weatherIcon(forecast.weatherCode),
                color: AppColors.sun,
                size: 42,
              ),
              const SizedBox(width: 12),
              Text(
                '${forecast.temperatureC.round()}°',
                style: Theme.of(context).textTheme.displayLarge
                    ?.copyWith(color: onPrimary, fontSize: 54, height: 1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  weatherDescription(forecast.weatherCode),
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: onPrimary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherMetrics extends StatelessWidget {
  const _WeatherMetrics({required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricTile(
            icon: Icons.speed_rounded,
            label: 'Pressure',
            value: '${forecast.pressureHpa.round()} hPa',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricTile(
            icon: Icons.water_drop_outlined,
            label: 'Precip.',
            value: '${forecast.precipitationMm.toStringAsFixed(1)} mm',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricTile(
            icon: Icons.air_rounded,
            label: 'Wind',
            value: '${forecast.windSpeedKmh.round()} km/h',
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: colors.primary, size: 19),
          const SizedBox(height: 5),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

class _ForecastDayRow extends StatelessWidget {
  const _ForecastDayRow({required this.day, required this.isToday});

  final WeatherDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = DateTime.tryParse(day.date);
    final dayLabel = date == null
        ? day.date
        : isToday
        ? 'Today'
        : MaterialLocalizations.of(context).narrowWeekdays[date.weekday % 7];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(dayLabel, style: theme.textTheme.bodyMedium),
          ),
          Icon(weatherIcon(day.weatherCode), size: 19, color: AppColors.sun),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              weatherDescription(day.weatherCode),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          if (day.precipitationMm > 0)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text(
                '${day.precipitationMm.toStringAsFixed(0)} mm',
                style: theme.textTheme.labelMedium,
              ),
            ),
          Text('${day.highC.round()}°', style: theme.textTheme.labelLarge),
          const SizedBox(width: 7),
          Text(
            '${day.lowC.round()}°',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({
    required this.message,
    required this.action,
    required this.onRetry,
    required this.onOpenSettings,
    this.debugDetails,
  });

  final String message;
  final String? debugDetails;
  final WeatherLocationAction action;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: TextStyle(color: colors.onErrorContainer)),
          if (debugDetails != null) ...[
            const SizedBox(height: 8),
            Text(
              debugDetails!,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Try again'),
              ),
              if (action != WeatherLocationAction.none)
                TextButton.icon(
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: const Text('Open settings'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatCurrentTime(BuildContext context, String value) {
  final dateText = value.length >= 10 ? value.substring(0, 10) : value;
  final timeText = value.length >= 16 ? value.substring(11, 16) : '';
  final date = DateTime.tryParse('${dateText}T00:00:00Z');
  final label = date == null
      ? dateText
      : MaterialLocalizations.of(context).formatMediumDate(date);
  return timeText.isEmpty ? label : '$label · $timeText local time';
}
