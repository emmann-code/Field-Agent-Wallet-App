import 'package:shared_preferences/shared_preferences.dart';

class SecureStorage {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _bvnKey = 'bvn';
  static const String _fcmTokenKey = 'fcm_token';

  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<String?> getBvn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_bvnKey);
  }

  Future<void> saveBvn(String bvn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bvnKey, bvn);
  }

  Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fcmTokenKey);
  }

  Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fcmTokenKey, token);
  }

  Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_bvnKey);
    await prefs.remove(_fcmTokenKey);
  }
}
