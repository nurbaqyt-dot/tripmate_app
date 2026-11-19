import 'package:equatable/equatable.dart';

import '../../domain/weather_failure.dart';
import '../../domain/weather_forecast.dart';

sealed class WeatherCubitState extends Equatable {
  const WeatherCubitState();
}

class WeatherCubitInitial extends WeatherCubitState {
  const WeatherCubitInitial();

  @override
  List<Object?> get props => [];
}

class WeatherCubitLoading extends WeatherCubitState {
  const WeatherCubitLoading(this.city);

  final String city;

  @override
  List<Object?> get props => [city];
}

class WeatherCubitLoaded extends WeatherCubitState {
  const WeatherCubitLoaded(this.forecast);

  final WeatherForecast forecast;

  @override
  List<Object?> get props => [forecast];
}

class WeatherCubitEmpty extends WeatherCubitState {
  const WeatherCubitEmpty();

  @override
  List<Object?> get props => [];
}

class WeatherCubitError extends WeatherCubitState {
  const WeatherCubitError(
    this.message, {
    this.debugDetails,
    this.locationAction = WeatherLocationAction.none,
  });

  final String message;
  final String? debugDetails;
  final WeatherLocationAction locationAction;

  @override
  List<Object?> get props => [message, debugDetails, locationAction];
}
