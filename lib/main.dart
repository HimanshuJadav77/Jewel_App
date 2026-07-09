import 'dart:ui';
import 'package:bhagwatiadmin/service/shared_preference_service.dart';
import 'package:bhagwatiadmin/splash.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

/// Main entry point of the Flutter application.
void main() async {
  /// runApp: Attaches the given widget to the screen.
  WidgetsFlutterBinding.ensureInitialized();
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
  /// Constructor for MyApp.
  const BhagwatiAdmin({super.key});

  /// Builds the user interface for this widget.
  ///
  /// @param context: The BuildContext for the widget.
  /// @return Widget: A MaterialApp that sets up the application's theme and home screen.

  @override
  Widget build(BuildContext context) {
    /// MaterialApp: A convenience widget that wraps a number of widgets that are commonly required for a Material Design app.
    return MaterialApp(
      /// debugShowCheckedModeBanner: Controls the display of the debug banner.
      debugShowCheckedModeBanner: false,

      /// theme: The theme data for the application.
      theme: ThemeData(
        /// colorScheme: Defines the color palette for the app.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),

        /// useMaterial3: Enables Material 3 design features.
        useMaterial3: true,
      ),

      /// home: The widget to show on the first screen of the app.
      home: const SplashScreen(),
    );
  }
}
