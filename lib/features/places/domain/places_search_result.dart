import 'package:equatable/equatable.dart';

import 'place.dart';

class PlacesSearchResult extends Equatable {
  PlacesSearchResult({
    required List<Place> places,
    required this.usingSampleData,
  }) : places = List<Place>.unmodifiable(places);

  final List<Place> places;
  final bool usingSampleData;

  @override
  List<Object?> get props => [places, usingSampleData];
}
