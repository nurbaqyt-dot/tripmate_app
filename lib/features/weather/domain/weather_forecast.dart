import 'package:equatable/equatable.dart';

/// Current conditions and a seven day forecast for a destination.
class WeatherForecast extends Equatable {
  const WeatherForecast({
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.currentTime,
    required this.temperatureC,
    required this.pressureHpa,
    required this.precipitationMm,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.days,
  });

  final String city;
  final String country;
  final double latitude;
  final double longitude;
  final String timezone;
  final String currentTime;
  final double temperatureC;
  final double pressureHpa;
  final double precipitationMm;
  final double windSpeedKmh;
  final int weatherCode;
  final List<WeatherDay> days;

  String get locationLabel => country.isEmpty ? city : '$city, $country';

  @override
  List<Object?> get props => [
    city,
    country,
    latitude,
    longitude,
    timezone,
    currentTime,
    temperatureC,
    pressureHpa,
    precipitationMm,
    windSpeedKmh,
    weatherCode,
    days,
  ];
}

class WeatherDay extends Equatable {
  const WeatherDay({
    required this.date,
    required this.weatherCode,
    required this.highC,
    required this.lowC,
    required this.precipitationMm,
  });

  /// ISO date returned in the forecast location's timezone.
  final String date;
  final int weatherCode;
  final double highC;
  final double lowC;
  final double precipitationMm;

  @override
  List<Object?> get props => [date, weatherCode, highC, lowC, precipitationMm];
}

String weatherDescription(int code) => switch (code) {
  0 => 'Clear sky',
  1 => 'Mainly clear',
  2 => 'Partly cloudy',
  3 => 'Overcast',
  45 || 48 => 'Fog',
  51 || 53 || 55 => 'Drizzle',
  56 || 57 => 'Freezing drizzle',
  61 || 63 || 65 => 'Rain',
  66 || 67 => 'Freezing rain',
  71 || 73 || 75 || 77 => 'Snow',
  80 || 81 || 82 => 'Rain showers',
  85 || 86 => 'Snow showers',
  95 || 96 || 99 => 'Thunderstorm',
  _ => 'Conditions unavailable',
};
