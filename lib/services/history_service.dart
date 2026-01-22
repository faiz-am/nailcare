import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  static const String _key = "history_list";

  static Future<void> saveHistory(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString(_key);

    List history = [];

    if (historyString != null) {
      history = jsonDecode(historyString);
    }

    history.insert(0, data); // paling baru di atas

    await prefs.setString(_key, jsonEncode(history));
  }

  static Future<List<dynamic>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString(_key);

    if (historyString != null) {
      return jsonDecode(historyString);
    }
    return [];
  }

  static Future<void> deleteHistory(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString(_key);

    if (historyString == null) return;

    List history = jsonDecode(historyString);
    history.removeAt(index);

    await prefs.setString(_key, jsonEncode(history));
  }
}
