import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/weather_failure.dart';
import '../../domain/weather_forecast.dart';

part 'weather_cubit_state.freezed.dart';

/// Freezed union for the weather screen's initial/loading/loaded/empty/error states.
@freezed
sealed class WeatherCubitState with _$WeatherCubitState {
  const factory WeatherCubitState.initial() = WeatherCubitInitial;
  const factory WeatherCubitState.loading(String city) = WeatherCubitLoading;
  const factory WeatherCubitState.loaded(WeatherForecast forecast) =
      WeatherCubitLoaded;
  const factory WeatherCubitState.empty() = WeatherCubitEmpty;
  const factory WeatherCubitState.error(
    String message, {
    String? debugDetails,
    @Default(WeatherLocationAction.none) WeatherLocationAction locationAction,
  }) = WeatherCubitError;
}
