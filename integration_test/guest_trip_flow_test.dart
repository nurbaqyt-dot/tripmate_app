import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tripmate/app.dart';
import 'package:tripmate/core/di/service_locator.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('continue as guest and load local trips', (tester) async {
    await _startFreshApp(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Let’s get you set up'), findsOneWidget);

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();
    expect(find.text('Continue as a guest?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Your trips'), findsOneWidget);
    expect(find.text('Kyoto'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign-up, create a trip and add a checklist item', (
    tester,
  ) async {
    await _startFreshApp(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Let’s get you set up'), findsOneWidget);

    final suffix = DateTime.now().microsecondsSinceEpoch
        .toString()
        .split('')
        .map((digit) => String.fromCharCode(97 + int.parse(digit)))
        .join();
    final authFields = find.byType(TextFormField);
    await tester.enterText(authFields.at(0), 'Traveler');
    await tester.enterText(authFields.at(1), '87000000001');
    await tester.enterText(authFields.at(2), 'traveler$suffix@gmail.com');
    await tester.enterText(authFields.at(3), '12345678');
    await tester.enterText(authFields.at(4), '12345678');
    await tester.ensureVisible(find.text('Sign up'));
    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);

    await tester.ensureVisible(find.text('New trip'));
    await tester.tap(find.text('New trip'));
    await tester.pumpAndSettle();
    final tripFields = find.byType(TextFormField);
    await tester.enterText(tripFields.at(0), 'Integration Journey');
    await tester.enterText(tripFields.at(1), 'Seoul');
    await tester.enterText(tripFields.at(4), '1500');
    await tester.ensureVisible(find.text('Create trip'));
    await tester.tap(find.text('Create trip'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Integration Journey'));
    await tester.tap(find.text('Integration Journey').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Checklist'));
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add item'));
    await tester.tap(find.text('Add item').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Travel adapter');
    await tester.tap(find.widgetWithText(FilledButton, 'Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Travel adapter'), findsOneWidget);
  });
}

Future<void> _startFreshApp(WidgetTester tester) async {
  await SharedPreferencesAsync().clear();
  await getIt.reset();
  configureDependencies(firebaseEnabled: false);
  await tester.pumpWidget(const ProviderScope(child: TripMateApp()));
  await tester.pumpAndSettle();
}
