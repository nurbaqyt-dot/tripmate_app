import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/config/firebase_config.dart';
import 'core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseEnabled = false;
  final options = FirebaseConfig.options;
  if (options != null) {
    try {
      await Firebase.initializeApp(options: options);
      firebaseEnabled = true;
    } on Object catch (error) {
      debugPrint('Firebase is unavailable; starting in local mode: $error');
    }
  }
  configureDependencies(firebaseEnabled: firebaseEnabled);
  runApp(
    const ProviderScope(
      observers: const [TripMateProviderObserver()],
      child: const TripMateApp(),
    ),
  );
}

final class TripMateProviderObserver extends ProviderObserver {
  const TripMateProviderObserver();

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (kDebugMode) debugPrint('Riverpod updated: ${context.provider.name}');
  }
}
