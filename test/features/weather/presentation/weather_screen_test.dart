import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/core/di/service_locator.dart';
import 'package:tripmate/core/routes/app_router.dart';
import 'package:tripmate/core/routes/app_routes.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies(firebaseEnabled: false);
  });

  tearDown(() => getIt.reset());

  testWidgets('Weather route provides WeatherCubit to the screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          initialRoute: AppRoutes.weather,
          onGenerateRoute: AppRouter.generateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weather'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
