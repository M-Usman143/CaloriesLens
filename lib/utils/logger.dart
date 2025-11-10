import 'package:flutter/foundation.dart';

class Logger {
  static void debug(String message) {
    if (kDebugMode) {
      print('DEBUG: $message');
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      print('INFO: $message');
    }
  }

  static void error(String message, [Object? error]) {
    if (kDebugMode) {
      print('ERROR: $message ${error ?? ''}');
    }
    // In production, you could send this to Crashlytics
  }
}