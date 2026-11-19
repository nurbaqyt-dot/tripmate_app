import '../../domain/place.dart';

/// REST Countries v5 response model, mapped to the domain entity at the edge.
class PlaceModel {
  const PlaceModel({
    required this.name,
    required this.region,
    this.capital,
    this.flagUrl,
    this.population,
  });

  final String name;
  final String region;
  final String? capital;
  final String? flagUrl;
  final int? population;

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final names = json['names'];
    final commonName = names is Map<String, dynamic> ? names['common'] : null;
    final regionValue = json['region'];
    if (commonName is! String || commonName.trim().isEmpty) {
      throw const FormatException('Country name is missing');
    }
    if (regionValue is! String) {
      throw const FormatException('Country region is missing');
    }

    String? capital;
    final capitals = json['capitals'];
    if (capitals is List && capitals.isNotEmpty) {
      final firstCapital = capitals.first;
      if (firstCapital is String) {
        capital = firstCapital;
      } else if (firstCapital is Map<String, dynamic>) {
        final capitalName = firstCapital['name'];
        if (capitalName is String) capital = capitalName;
      }
    }

    final flag = json['flag'];
    final flagUrl = flag is Map<String, dynamic> ? flag['url_png'] : null;
    final populationValue = json['population'];
    return PlaceModel(
      name: commonName,
      region: regionValue,
      capital: capital,
      flagUrl: flagUrl is String && flagUrl.isNotEmpty ? flagUrl : null,
      population: populationValue is num ? populationValue.toInt() : null,
    );
  }

  Place toEntity() => Place(
    name: name,
    region: region,
    capital: capital,
    flagUrl: flagUrl,
    population: population,
  );
}
