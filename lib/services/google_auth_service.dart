import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GoogleAuthService {
  static const String baseUrl = "https://interestedly-fawnlike-sachiko.ngrok-free.dev";
  static const String tokenKey = "access_token";
  static const String emailKey = "user_email";

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        "158184639420-8sop155jrmbah859fk2g0c3tulcchl5f.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  static Future<bool> loginWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return false;

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) return false;

      final res = await http.post(
        Uri.parse("$baseUrl/api/auth/google"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id_token": idToken}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(tokenKey, data["access_token"]);

        /// 🔥 PENTING
        await prefs.setString(emailKey, data["user"]["email"]);

        return true;
      }

      return false;
    } catch (e) {
      print("Google Login Error: $e");
      return false;
    }
  }

  static Future<void> logout() async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
