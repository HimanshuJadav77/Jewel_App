import 'package:flutter/foundation.dart';

/// Utility class for structured logging across the application.
class AppLogger {
  AppLogger._();

  static void d(String message, [String? tag]) {
    if (kDebugMode) {
      debugPrint('🐛 [DEBUG]${tag != null ? " [$tag]" : ""}: $message');
    }
  }

  static void i(String message, [String? tag]) {
    debugPrint('ℹ️ [INFO]${tag != null ? " [$tag]" : ""}: $message');
  }

  static void w(String message, [String? tag]) {
    debugPrint('⚠️ [WARN]${tag != null ? " [$tag]" : ""}: $message');
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace, String? tag]) {
    debugPrint('❌ [ERROR]${tag != null ? " [$tag]" : ""}: $message');
    if (error != null) debugPrint('   Details: $error');
    if (stackTrace != null && kDebugMode) debugPrint('   Stack: $stackTrace');
  }
}
