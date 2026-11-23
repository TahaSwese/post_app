import 'dart:async';
import 'package:flutter/material.dart';
import 'app/app.dart';
import 'injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/resources/app_observer.dart';

Future<void> bootstrap() async {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      Bloc.observer = AppObserver();

      // Gracefully no-op if Firebase is not yet configured
      try {
        // e.g. await Firebase.initializeApp();
      } catch (_) {}

      await initDependencies();

      runApp(const App());
    },
    (error, stackTrace) {
      debugPrint('Unhandled error: $error\n$stackTrace');
    },
  );
}
