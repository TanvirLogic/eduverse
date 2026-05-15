import 'package:shared_preferences/shared_preferences.dart';

/// Service to handle local persistent data using SharedPreferences.
class AppPreferences {
  static const String _keyLastEmail = 'last_used_email';

  final SharedPreferences _prefs;

  AppPreferences(this._prefs);

  Future<void> saveLastEmail(String email) async {
    await _prefs.setString(_keyLastEmail, email);
  }

  String? getLastEmail() {
    return _prefs.getString(_keyLastEmail);
  }
}
