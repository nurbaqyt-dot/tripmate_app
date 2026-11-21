import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/place.dart';

part 'places_state.freezed.dart';

/// Freezed union for country search loading, empty, success and failure states.
@freezed
sealed class PlacesState with _$PlacesState {
  const factory PlacesState.initial() = PlacesInitial;
  const factory PlacesState.loading({
    required String query,
    required String region,
  }) = PlacesLoading;
  const factory PlacesState.loaded({
    required List<Place> places,
    required String query,
    required String region,
    required bool usingSampleData,
  }) = PlacesLoaded;
  const factory PlacesState.empty({
    required String query,
    required String region,
  }) = PlacesEmpty;
  const factory PlacesState.error({
    required String message,
    required String query,
    required String region,
    String? debugDetails,
  }) = PlacesError;
}
