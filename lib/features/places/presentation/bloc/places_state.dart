import 'package:equatable/equatable.dart';

import '../../domain/place.dart';

sealed class PlacesState extends Equatable {
  const PlacesState();
}

class PlacesInitial extends PlacesState {
  const PlacesInitial();

  @override
  List<Object?> get props => [];
}

class PlacesLoading extends PlacesState {
  const PlacesLoading({required this.query, required this.region});

  final String query;
  final String region;

  @override
  List<Object?> get props => [query, region];
}

class PlacesLoaded extends PlacesState {
  PlacesLoaded({
    required List<Place> places,
    required this.query,
    required this.region,
    required this.usingSampleData,
  }) : places = List<Place>.unmodifiable(places);

  final List<Place> places;
  final String query;
  final String region;
  final bool usingSampleData;

  @override
  List<Object?> get props => [places, query, region, usingSampleData];
}

class PlacesEmpty extends PlacesState {
  const PlacesEmpty({required this.query, required this.region});

  final String query;
  final String region;

  @override
  List<Object?> get props => [query, region];
}

class PlacesError extends PlacesState {
  const PlacesError({
    required this.message,
    required this.query,
    required this.region,
    this.debugDetails,
  });

  final String message;
  final String query;
  final String region;
  final String? debugDetails;

  @override
  List<Object?> get props => [message, query, region, debugDetails];
}
