import 'package:freezed_annotation/freezed_annotation.dart';

part 'weather_forecast.freezed.dart';

/// Current conditions and a seven day forecast for a destination.
@freezed
abstract class WeatherForecast with _$WeatherForecast {
  const factory WeatherForecast({
    required String city,
    required String country,
    required double latitude,
    required double longitude,
    required String timezone,
    required String currentTime,
    required double temperatureC,
    required double pressureHpa,
    required double precipitationMm,
    required double windSpeedKmh,
    required int weatherCode,
    required List<WeatherDay> days,
  }) = _WeatherForecast;

  const WeatherForecast._();

  String get locationLabel => country.isEmpty ? city : '$city, $country';
}

/// One calendar day in a forecast, using the destination's local date.
@freezed
abstract class WeatherDay with _$WeatherDay {
  const factory WeatherDay({
    /// ISO date returned in the forecast location's timezone.
    required String date,
    required int weatherCode,
    required double highC,
    required double lowC,
    required double precipitationMm,
  }) = _WeatherDay;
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
