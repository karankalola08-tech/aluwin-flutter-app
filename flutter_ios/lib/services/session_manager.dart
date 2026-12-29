import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String keyIsLoggedIn = 'Key_Is_Logged_In';
  static const String keyUsername = 'Key_session_Username';
  static const String keyDesignation = 'Key_session_Designation';
  static const String keyEmail = 'Key_session_Email';
  static const String keyPhone = 'Key_session_Phone';
  static const String keyAluRate = 'Key_session_Alu_Rate';

  static Future<void> createSession({
    required String username,
    required String designation,
    required String email,
    required String phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIsLoggedIn, true);
    await prefs.setString(keyUsername, username.trim());
    await prefs.setString(keyDesignation, designation.trim());
    await prefs.setString(keyEmail, email.trim());
    await prefs.setString(keyPhone, phone.trim());
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIsLoggedIn) ?? false;
  }

  static Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyUsername) ?? 'User';
  }

  static Future<String> getDesignation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyDesignation) ?? 'Site Engineer';
  }

  static Future<bool> isAdmin() async {
    final desig = await getDesignation();
    return desig.toLowerCase() == 'admin' || desig.toLowerCase() == 'administrator';
  }

  static Future<void> saveAluRate(String rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyAluRate, rate.trim());
  }

  static Future<String> getAluRate() async {
    final prefs = await SharedPreferences.getInstance();
    final rate = prefs.getString(keyAluRate);
    return (rate == null || rate.trim().isEmpty) ? '0' : rate.trim();
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
