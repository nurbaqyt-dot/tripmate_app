import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tripmate/features/trips/domain/trip.dart';
import 'package:tripmate/features/trips/domain/trips_repository.dart';
import 'package:tripmate/features/trips/domain/usecases/merge_guest_trips.dart';

class _TripsRepositoryMock extends Mock implements TripsRepository {}

void main() {
  test(
    'MergeGuestTrips forwards the device snapshot to the repository',
    () async {
      final repository = _TripsRepositoryMock();
      final trips = [
        Trip(
          id: 'guest-trip-1',
          title: 'Kyoto',
          country: 'Japan',
          city: 'Kyoto',
          startDate: DateTime(2032, 4, 10),
          endDate: DateTime(2032, 4, 15),
          budget: 800,
          coverId: 'kyoto',
        ),
      ];
      when(() => repository.mergeGuestTrips(trips)).thenAnswer((_) async {});

      await MergeGuestTrips(repository)(trips);

      verify(() => repository.mergeGuestTrips(trips)).called(1);
    },
  );
}
