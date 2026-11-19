/// Current conditions and a seven day forecast for a destination.
class WeatherForecast {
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

  factory WeatherForecast.fromJson(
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

class WeatherDay {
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
