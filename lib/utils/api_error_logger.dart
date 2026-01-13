import 'package:shared_preferences/shared_preferences.dart';

class ApiErrorLogger {
  static const _key = "api_errors";

  /// Save a new error to SharedPreferences
  static Future<void> logError(String error) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> errors = prefs.getStringList(_key) ?? [];

    final String timestamp = DateTime.now().toIso8601String();
    errors.add("[$timestamp] $error");

    await prefs.setStringList(_key, errors);
  }

  /// Get all saved errors
  static Future<List<String>> getErrors() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  /// Clear all errors
  static Future<void> clearErrors() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
