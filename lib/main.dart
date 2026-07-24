import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'package:bhagwatiadmin/core/config/app_config.dart';
import 'package:bhagwatiadmin/core/services/shared_preference_service.dart';
import 'package:bhagwatiadmin/core/theme/app_theme.dart';
import 'package:bhagwatiadmin/core/routing/app_router.dart';
import 'package:bhagwatiadmin/firebase_options.dart';

/// Main entry point of the Flutter application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.init();
  await SharedPreferenceService().init(); // Preload prefs
  runApp(const BhagwatiAdmin());
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // For any other (non-Flutter) Dart errors
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
}

/// The root widget of this application.
class BhagwatiAdmin extends StatelessWidget {
  const BhagwatiAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
