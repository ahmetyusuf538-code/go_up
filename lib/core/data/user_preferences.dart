import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  static const _restSecondsKey = 'user_rest_seconds';

  static const defaultRestSeconds = 30;

  static Future<int?> getRestSeconds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_restSecondsKey);
  }

  static Future<void> setRestSeconds(int? seconds) async {
    final prefs = await SharedPreferences.getInstance();
    if (seconds == null) {
      await prefs.remove(_restSecondsKey);
    } else {
      await prefs.setInt(_restSecondsKey, seconds);
    }
  }
}
