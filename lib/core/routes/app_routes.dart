import '../../features/trips/domain/trip.dart';

class AppRoutes {
  const AppRoutes._();

  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String trips = '/trips';
  static const String newTrip = '/new-trip';
  static const String explore = '/explore';
  static const String weather = '/weather';
  static const String streamsLab = '/streams-lab';
  static const String profile = '/profile';
  static const String stateLab = '/state-lab';
  static const String keysLab = '/keys-lab';
  static const String documents = '/documents';
  static const String tripDetails = '/trip-details';
  static const String chooseCover = '/choose-cover';
}

/// Аргументы именованного маршрута деталей поездки.
class TripDetailsArguments {
  const TripDetailsArguments({required this.trip, this.heroTag});

  final Trip trip;
  final String? heroTag;
}

class WeatherScreenArguments {
  const WeatherScreenArguments({this.city = '', this.country = ''});

  final String city;
  final String country;
}
