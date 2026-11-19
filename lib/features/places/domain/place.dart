import 'package:equatable/equatable.dart';

/// Краткие сведения о стране или сохранённом месте.
class Place extends Equatable {
  const Place({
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

  @override
  List<Object?> get props => [name, capital, region, flagUrl, population];

  // Блок 8.1: вручную читаем вложенный ответ REST Countries v5.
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

  Map<String, dynamic> toJson() {
    return {
      'names': {'common': name},
      'capitals': capital == null ? <String>[] : [capital],
      'region': region,
      'flag': flagUrl == null ? <String, dynamic>{} : {'url_png': flagUrl},
      'population': population,
    };
  }

  Place copyWith({
    String? name,
    String? region,
    String? capital,
    String? flagUrl,
    int? population,
    bool clearCapital = false,
    bool clearFlagUrl = false,
    bool clearPopulation = false,
  }) {
    return Place(
      name: name ?? this.name,
      region: region ?? this.region,
      capital: clearCapital ? null : capital ?? this.capital,
      flagUrl: clearFlagUrl ? null : flagUrl ?? this.flagUrl,
      population: clearPopulation ? null : population ?? this.population,
    );
  }
}
