import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/features/trips/presentation/new_trip_screen.dart';

void main() {
  testWidgets('shows form errors when a trip is saved without required data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: NewTripScreen()));

    await tester.scrollUntilVisible(
      find.text('Create trip'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create trip'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required'), findsNWidgets(2));
    expect(find.text('Enter a budget'), findsOneWidget);
    expect(find.text('Please fix the errors in the form.'), findsOneWidget);
  });
}
