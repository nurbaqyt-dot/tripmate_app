import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/features/places/data/models/place_model.dart';

void main() {
  test('reads the nested REST Countries v5 fields', () {
    final place = PlaceModel.fromJson({
      'names': {'common': 'Japan'},
      'capitals': [
        {'name': 'Tokyo'},
      ],
      'region': 'Asia',
      'flag': {'url_png': 'https://flags.example/jp.png'},
      'population': 125000000,
    });

    expect(place.name, 'Japan');
    expect(place.capital, 'Tokyo');
    expect(place.region, 'Asia');
    expect(place.population, 125000000);
    expect(place.toEntity().flagUrl, 'https://flags.example/jp.png');
  });

  test('reports unexpected responses as a format error', () {
    expect(
      () => PlaceModel.fromJson({'region': 'Asia'}),
      throwsFormatException,
    );
  });
}
