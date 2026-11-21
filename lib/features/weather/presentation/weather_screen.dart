import 'package:flutter/material.dart';

import '../../../core/widgets/adaptive_scaffold.dart';
import 'trip_weather_card.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({required this.city, required this.country, super.key});

  final String city;
  final String country;

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      selectedIndex: 2,
      onDestinationSelected: (index) => navigateToMainSection(context, index),
      appBar: AppBar(
        title: const Text('Weather'),
        leading: IconButton(
          tooltip: 'Back to trips',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(
                  'Forecast for your next trip',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Check conditions at your destination or search for another city.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                TripWeatherCard(city: city, country: country),
                const SizedBox(height: 16),
                Text(
                  'Forecasts use local time at the selected location. Temperatures are shown in °C.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
