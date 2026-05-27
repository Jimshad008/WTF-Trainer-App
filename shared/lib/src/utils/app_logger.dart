import 'package:flutter/foundation.dart';

class AppLogger {
  static final List<String> _logs = [];

  static List<String> get logs => _logs;

  static void info(String tag, String message) {
    final logMessage = '[INFO] [$tag] ${DateTime.now().toIso8601String()}: $message';
    _addLog(logMessage);
  }

  static void error(String tag, String message, [dynamic error, StackTrace? stackTrace]) {
    final logMessage = '[ERROR] [$tag] ${DateTime.now().toIso8601String()}: $message\nError: $error\nStack: $stackTrace';
    _addLog(logMessage);
  }

  static void _addLog(String message) {
    _logs.add(message);
    if (_logs.length > 50) {
      _logs.removeAt(0); // Keep last 50 logs
    }
    if (kDebugMode) {
      print(message);
    }
  }
}
