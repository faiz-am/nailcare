import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "https://interestedly-fawnlike-sachiko.ngrok-free.dev";
  static const String tokenKey = "access_token";
  static const String emailKey = "user_email";

  /// LOGIN
  static Future<bool> login(String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/api/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(tokenKey, data["access_token"]);
      await prefs.setString(emailKey, data["user"]["email"]);
      return true;
    }
    return false;
  }

  /// REGISTER
  static Future<bool> register(String username, String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/api/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );

    return res.statusCode == 201;
  }

  /// GET TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  /// GET USERNAME (PAKAI EMAIL DEPAN)
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(emailKey);
    if (email == null) return null;
    return email.split("@").first;
  }

  /// CHECK LOGIN
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  /// LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
