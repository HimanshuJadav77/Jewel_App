import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralized configuration class for application settings loaded from environment variables.
class AppConfig {
  AppConfig._();

  /// Loads environment variables from the `.env` file.
  static Future<void> init() async {
    await dotenv.load(fileName: ".env");
  }

  /// App name
  static String get appName => dotenv.get('APP_NAME', fallback: 'Bhagwati Admin');

  /// Environment mode (development, staging, production)
  static String get environment => dotenv.get('ENVIRONMENT', fallback: 'development');

  /// API base URL for Laravel/Node.js backend
  static String get apiBaseUrl => dotenv.get('API_BASE_URL', fallback: 'http://127.0.0.1:8000/api/admin/v1');

  /// Thermal/Barcode Print server URL
  static String get printServerUrl => dotenv.get('PRINT_SERVER_URL', fallback: 'http://192.168.149.76:8000/print-tag');

  /// Socket server URL for real-time updates
  static String get socketUrl => dotenv.get('SOCKET_URL', fallback: '');

  /// Default currency code
  static String get defaultCurrency => dotenv.get('DEFAULT_CURRENCY', fallback: 'INR');

  /// Returns true if app is running in development mode
  static bool get isDev => environment == 'development';
}
