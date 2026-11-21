import 'package:freezed_annotation/freezed_annotation.dart';

part 'place.freezed.dart';

/// Краткие сведения о стране или сохранённом месте.
@freezed
abstract class Place with _$Place {
  const factory Place({
    required String name,
    required String region,
    String? capital,
    String? flagUrl,
    int? population,
  }) = _Place;

  // REST Countries v5 returns names.common and a nested flag object.
  factory Place.fromJson(Map<String, dynamic> json) {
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

    return Place(
      name: commonName,
      region: regionValue,
      capital: capital,
      flagUrl: flagUrl is String && flagUrl.isNotEmpty ? flagUrl : null,
      population: populationValue is num ? populationValue.toInt() : null,
    );
  }
}

extension PlaceJson on Place {
  Map<String, dynamic> toJson() => {
    'names': {'common': name},
    'capitals': capital == null ? <String>[] : [capital],
    'region': region,
    'flag': flagUrl == null ? <String, dynamic>{} : {'url_png': flagUrl},
    'population': population,
  };
}
