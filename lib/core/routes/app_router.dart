import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../models/cover_preset.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/places/presentation/explore_screen.dart';
import '../../features/places/presentation/places_provider.dart';
import '../../features/places/data/places_local_data_source.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/state_lab_screen.dart';
import '../../features/places/presentation/bloc/places_bloc.dart';
import '../../features/places/presentation/bloc/places_event.dart';
import '../../features/trips/presentation/cover_picker_screen.dart';
import '../../features/trips/domain/trip.dart';
import '../../features/trips/presentation/new_trip_screen.dart';
import '../../features/trips/presentation/trip_detail_screen.dart';
import '../../features/trips/presentation/trip_home_screen.dart';
import '../../features/weather/presentation/weather_screen.dart';
import '../../features/streams_lab/presentation/streams_lab_screen.dart';
import '../../features/weather/presentation/cubit/weather_cubit.dart';
import 'app_routes.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case AppRoutes.auth:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthScreen(),
        );
      case AppRoutes.trips:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const TripHomeScreen(),
        );
      case AppRoutes.newTrip:
        return MaterialPageRoute<Trip>(
          settings: settings,
          builder: (_) => const NewTripScreen(),
        );
      case AppRoutes.explore:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => ChangeNotifierProvider<PlacesProvider>(
            create: (_) => PlacesProvider(
              localDataSource: context.read<PlacesLocalDataSource>(),
            ),
            child: const ExploreScreen(),
          ),
        );
      case AppRoutes.weather:
        final arguments = settings.arguments;
        final weatherArguments = arguments is WeatherScreenArguments
            ? arguments
            : const WeatherScreenArguments();
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => WeatherScreen(
            city: weatherArguments.city,
            country: weatherArguments.country,
          ),
        );
      case AppRoutes.streamsLab:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<PlacesBloc>(
                create: (_) => PlacesBloc()..add(const PlacesRefreshed()),
              ),
              BlocProvider<WeatherCubit>(create: (_) => WeatherCubit()),
            ],
            child: const StreamsLabScreen(),
          ),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case AppRoutes.stateLab:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const StateLabScreen(),
        );
      case AppRoutes.tripDetails:
        final arguments = settings.arguments;
        if (arguments is TripDetailsArguments) {
          return MaterialPageRoute<Trip>(
            settings: settings,
            builder: (_) => TripDetailScreen(
              trip: arguments.trip,
              heroTag: arguments.heroTag,
            ),
          );
        }
        return _unknownRoute(settings);
      case AppRoutes.chooseCover:
        final coverId = settings.arguments;
        return MaterialPageRoute<CoverPreset>(
          settings: settings,
          builder: (_) => CoverPickerScreen(
            initialCoverId: coverId is String ? coverId : 'alps',
          ),
        );
      default:
        return _unknownRoute(settings);
    }
  }

  static Route<dynamic> _unknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        body: Center(
          child: Text('Page not found: ${settings.name ?? 'unknown'}'),
        ),
      ),
    );
  }
}
