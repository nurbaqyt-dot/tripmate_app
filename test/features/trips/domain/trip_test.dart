import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/features/places/domain/place.dart';
import 'package:tripmate/features/trips/domain/packing_item.dart';
import 'package:tripmate/features/trips/domain/trip.dart';

void main() {
  group('Trip', () {
    test('calculates duration and checklist progress', () {
      final trip = Trip(
        id: 'trip-1',
        title: 'Weekend in Kyoto',
        country: 'Japan',
        city: 'Kyoto',
        startDate: DateTime(2030, 4, 1),
        endDate: DateTime(2030, 4, 8),
        budget: 1200,
        coverId: 'kyoto',
        packingItems: const [
          PackingItem(
            id: 'one',
            title: 'Passport',
            category: PackingCategory.documents,
            isDone: true,
            position: 0,
          ),
          PackingItem(
            id: 'two',
            title: 'Adapter',
            category: PackingCategory.electronics,
            isDone: false,
            position: 1,
          ),
        ],
      );

      expect(trip.daysCount, 7);
      expect(trip.packedCount, 1);
      expect(trip.packingProgress, 0.5);
    });

    test('round trips nested places and packing items through JSON', () {
      final original = Trip(
        id: 'trip-2',
        title: 'Tokyo',
        country: 'Japan',
        city: 'Tokyo',
        startDate: DateTime(2031, 5, 10),
        endDate: DateTime(2031, 5, 17),
        budget: 2300.5,
        coverId: 'tokyo',
        note: 'Visit the museum',
        packingItems: const [
          PackingItem(
            id: 'item-1',
            title: 'Camera',
            category: PackingCategory.electronics,
            isDone: true,
            position: 0,
          ),
        ],
        places: const [
          Place(
            name: 'Japan',
            region: 'Asia',
            capital: 'Tokyo',
            flagUrl: 'https://example.test/japan.png',
            population: 125000000,
          ),
        ],
      );

      final encoded = jsonEncode(original.toJson());
      final restored = Trip.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );

      expect(restored, original);
      expect(restored.places.single.capital, 'Tokyo');
      expect(restored.packingItems.single.isDone, isTrue);
    });
  });
}
