import '../../domain/weather_forecast.dart';

/// Open-Meteo response mapper. The domain model stays independent of JSON.
class WeatherForecastModel {
  const WeatherForecastModel._();

  static WeatherForecast fromJson(
    Map<String, dynamic> json, {
    required String city,
    required String country,
    required double latitude,
    required double longitude,
  }) {
    final current = json['current'];
    final daily = json['daily'];
    if (current is! Map<String, dynamic> || daily is! Map<String, dynamic>) {
      throw const FormatException(
        'Weather response is missing current or daily data.',
      );
    }

    final times = daily['time'];
    final codes = daily['weather_code'];
    final highs = daily['temperature_2m_max'];
    final lows = daily['temperature_2m_min'];
    final rain = daily['precipitation_sum'];
    if (times is! List ||
        codes is! List ||
        highs is! List ||
        lows is! List ||
        rain is! List) {
      throw const FormatException(
        'Weather response is missing the daily forecast.',
      );
    }

    final dayCount = [
      times.length,
      codes.length,
      highs.length,
      lows.length,
      rain.length,
    ].reduce((left, right) => left < right ? left : right);
    if (dayCount == 0) {
      throw const FormatException(
        'Weather response contains no forecast days.',
      );
    }

    final forecastDays = <WeatherDay>[];
    for (var index = 0; index < dayCount; index++) {
      final date = times[index];
      if (date is! String) {
        throw const FormatException(
          'Weather response contains an invalid forecast date.',
        );
      }
      forecastDays.add(
        WeatherDay(
          date: date,
          weatherCode: _integer(codes[index], 'weather_code'),
          highC: _number(highs[index], 'temperature_2m_max'),
          lowC: _number(lows[index], 'temperature_2m_min'),
          precipitationMm: _number(rain[index], 'precipitation_sum'),
        ),
      );
    }

    final time = current['time'];
    if (time is! String) {
      throw const FormatException(
        'Weather response contains an invalid current time.',
      );
    }
    return WeatherForecast(
      city: city,
      country: country,
      latitude: latitude,
      longitude: longitude,
      timezone: json['timezone'] is String
          ? json['timezone'] as String
          : 'auto',
      currentTime: time,
      temperatureC: _number(current['temperature_2m'], 'temperature_2m'),
      pressureHpa: _number(current['pressure_msl'], 'pressure_msl'),
      precipitationMm: _number(current['precipitation'], 'precipitation'),
      windSpeedKmh: _number(current['wind_speed_10m'], 'wind_speed_10m'),
      weatherCode: _integer(current['weather_code'], 'weather_code'),
      days: List<WeatherDay>.unmodifiable(forecastDays),
    );
  }

  static double _number(Object? value, String field) {
    if (value is num) return value.toDouble();
    throw FormatException('Weather response has an invalid $field value.');
  }

  static int _integer(Object? value, String field) {
    if (value is num) return value.toInt();
    throw FormatException('Weather response has an invalid $field value.');
  }
}
