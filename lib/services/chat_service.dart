import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  static const String baseUrl = "https://api.cukimay.online/chat";

  static Future<String> sendMessage(String message) async {
    try {
      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "question": message, // 🔥 DIUBAH DI SINI
            }),
          )
          .timeout(const Duration(seconds: 15));

      print("STATUS CODE: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Sesuaikan dengan response backend kamu
        return data["answer"] ??
               data["reply"] ??
               data["response"] ??
               "Tidak ada balasan";
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("ERROR: $e");
      rethrow;
    }
  }
}
