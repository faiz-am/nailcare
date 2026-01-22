import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class CommentService {
  static const String baseUrl = "https://interestedly-fawnlike-sachiko.ngrok-free.dev";

  /// GET COMMENTS (PUBLIK)
  static Future<List<Map<String, dynamic>>> getComments() async {
    try {
      final res = await http.get(
        Uri.parse("$baseUrl/api/comments"),
      );

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      print("Gagal ambil komentar: $e");
      return [];
    }
  }

  /// ADD COMMENT (WAJIB LOGIN)
  static Future<bool> addComment(String content) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) return false;

      final res = await http.post(
        Uri.parse("$baseUrl/api/comments"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "content": content,
        }),
      );

      return res.statusCode == 201;
    } catch (e) {
      print("Gagal kirim komentar: $e");
      return false;
    }
  }
}
