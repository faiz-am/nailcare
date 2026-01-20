import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class HistoryService {
  static const String baseUrl = "http://192.168.1.7:5000";
  static const String tokenKey = "access_token";

  /// SAVE HISTORY
  static Future<bool> saveHistory(File image) async {
    final token = await AuthService.getToken();
    if (token == null) return false;

    final request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/api/history"),
    );

    request.headers["Authorization"] = "Bearer $token";

    request.files.add(
      await http.MultipartFile.fromPath("image", image.path),
    );

    final response = await request.send();
    return response.statusCode == 201;
  }

  /// GET HISTORY
  static Future<List<dynamic>> fetchHistory() async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception("Belum login");

    final res = await http.get(
      Uri.parse("$baseUrl/api/history"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception("Gagal memuat history");
  }

  /// DELETE HISTORY
  static Future<bool> deleteHistory(int id) async {
    final token = await AuthService.getToken();
    if (token == null) return false;

    final res = await http.delete(
      Uri.parse("$baseUrl/api/history/$id"),
      headers: {"Authorization": "Bearer $token"},
    );

    return res.statusCode == 200;
  }
}
