import 'package:equatable/equatable.dart';

sealed class PlacesEvent extends Equatable {
  const PlacesEvent();
}

class PlacesQueryChanged extends PlacesEvent {
  const PlacesQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class PlacesRegionSelected extends PlacesEvent {
  const PlacesRegionSelected(this.region);

  final String region;

  @override
  List<Object?> get props => [region];
}

class PlacesRefreshed extends PlacesEvent {
  const PlacesRefreshed();

  @override
  List<Object?> get props => [];
}
