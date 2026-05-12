import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'src/app/app.dart';
import 'src/core/di/providers.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase — wrapped in try-catch so the app runs
      // even with placeholder credentials (demo mode activates automatically)
      try {
        await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform);
      } catch (e) {
        debugPrint('⚠️ Firebase init failed (running in demo mode): $e');
      }

      final preferences = await SharedPreferences.getInstance();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
      };

      runApp(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: const FashionStoreApp(),
        ),
      );
    },
    (error, stackTrace) {
      debugPrint('Unhandled error: $error');
    },
  );
}
