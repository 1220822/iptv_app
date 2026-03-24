import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyServerUrl = 'server_url';
  static const String _keyUsername = 'username';
  static const String _keyPassword = 'password';
  static const String _keyEpgUrl = 'epg_url';

  static Future<void> saveCredentials({
    required String serverUrl,
    required String username,
    required String password,
    required String epgUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyServerUrl, serverUrl);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
    await prefs.setString(_keyEpgUrl, epgUrl);
  }

  static Future<Map<String, String?>> getCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'serverUrl': prefs.getString(_keyServerUrl),
      'username': prefs.getString(_keyUsername),
      'password': prefs.getString(_keyPassword),
      'epgUrl': prefs.getString(_keyEpgUrl),
    };
  }

  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyServerUrl);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyPassword);
    await prefs.remove(_keyEpgUrl);
  }
}
