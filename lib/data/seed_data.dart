import '../features/places/domain/place.dart';
import '../features/trips/domain/packing_item.dart';
import '../features/trips/domain/trip.dart';

/// Демонстрационные данные. Их можно заменить или удалить при подключении хранилища.
class SeedData {
  const SeedData._();

  static final List<Trip> trips = [
    Trip(
      id: 'trip-kyoto',
      title: 'Kyoto',
      country: 'Japan',
      city: 'Kyoto',
      startDate: DateTime(2027, 4, 18),
      endDate: DateTime(2027, 4, 26),
      budget: 1850,
      coverId: 'kyoto',
      packingItems: const [
        PackingItem(
          id: 'kyoto-passport',
          title: 'Passport and travel documents',
          category: PackingCategory.documents,
          isDone: true,
          position: 0,
        ),
        PackingItem(
          id: 'kyoto-shoes',
          title: 'Comfortable walking shoes',
          category: PackingCategory.clothing,
          isDone: false,
          position: 1,
        ),
        PackingItem(
          id: 'kyoto-camera',
          title: 'Camera and charger',
          category: PackingCategory.electronics,
          isDone: false,
          position: 2,
        ),
      ],
      places: const [
        Place(
          name: 'Japan',
          capital: 'Tokyo',
          region: 'Asia',
          population: 125700000,
        ),
      ],
    ),
    Trip(
      id: 'trip-banff',
      title: 'Banff',
      country: 'Canada',
      city: 'Alberta',
      startDate: DateTime(2027, 4, 26),
      endDate: DateTime(2027, 5, 3),
      budget: 1600,
      coverId: 'banff',
      packingItems: const [
        PackingItem(
          id: 'banff-jacket',
          title: 'Warm waterproof jacket',
          category: PackingCategory.clothing,
          isDone: false,
          position: 0,
        ),
        PackingItem(
          id: 'banff-docs',
          title: 'Passport and travel documents',
          category: PackingCategory.documents,
          isDone: false,
          position: 1,
        ),
      ],
      places: const [
        Place(
          name: 'Canada',
          capital: 'Ottawa',
          region: 'Americas',
          population: 40097761,
        ),
      ],
    ),
    Trip(
      id: 'trip-amalfi',
      title: 'Amalfi Coast',
      country: 'Italy',
      city: 'Positano',
      startDate: DateTime(2027, 6, 8),
      endDate: DateTime(2027, 6, 16),
      budget: 2400,
      coverId: 'amalfi',
      packingItems: const [
        PackingItem(
          id: 'amalfi-sunscreen',
          title: 'Sunscreen and sunglasses',
          category: PackingCategory.toiletries,
          isDone: false,
          position: 0,
        ),
        PackingItem(
          id: 'amalfi-camera',
          title: 'Camera and charger',
          category: PackingCategory.electronics,
          isDone: false,
          position: 1,
        ),
      ],
      places: const [
        Place(
          name: 'Italy',
          capital: 'Rome',
          region: 'Europe',
          population: 58870762,
        ),
      ],
    ),
    Trip(
      id: 'trip-reykjavik',
      title: 'Reykjavik',
      country: 'Iceland',
      city: 'Reykjavik',
      startDate: DateTime(2027, 9, 2),
      endDate: DateTime(2027, 9, 9),
      budget: 2100,
      coverId: 'reykjavik',
      packingItems: const [
        PackingItem(
          id: 'reykjavik-coat',
          title: 'Waterproof layers',
          category: PackingCategory.clothing,
          isDone: false,
          position: 0,
        ),
        PackingItem(
          id: 'reykjavik-docs',
          title: 'Passport and travel documents',
          category: PackingCategory.documents,
          isDone: false,
          position: 1,
        ),
      ],
      places: const [
        Place(
          name: 'Iceland',
          capital: 'Reykjavik',
          region: 'Europe',
          population: 393349,
        ),
      ],
    ),
  ];
}
