import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tripmate/features/trips/domain/trip.dart';
import 'package:tripmate/features/trips/domain/trips_repository.dart';
import 'package:tripmate/features/trips/domain/usecases/save_trip.dart';

class _TripsRepositoryMock extends Mock implements TripsRepository {}

class _TripFake extends Fake implements Trip {}

void main() {
  setUpAll(() => registerFallbackValue(_TripFake()));

  test('SaveTrip delegates the model to the repository', () async {
    final repository = _TripsRepositoryMock();
    final trip = Trip(
      id: 'trip-3',
      title: 'Rome',
      country: 'Italy',
      city: 'Rome',
      startDate: DateTime(2032, 6, 1),
      endDate: DateTime(2032, 6, 4),
      budget: 700,
      coverId: 'amalfi',
    );
    when(() => repository.saveTrip(any())).thenAnswer((_) async {});

    await SaveTrip(repository)(trip);

    verify(() => repository.saveTrip(trip)).called(1);
  });
}
