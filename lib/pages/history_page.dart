import 'package:flutter/material.dart';
import '../services/history_service.dart';
import '../services/auth_service.dart';
import '../auth/login_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadHistory();
  }

  /// 🔐 LOGIN GUARD + LOAD DATA
  Future<List<dynamic>> _loadHistory() async {
    final loggedIn = await AuthService.isLoggedIn();
    if (!loggedIn) {
      throw Exception("LOGIN_REQUIRED");
    }
    return HistoryService.fetchHistory();
  }

  /// 🗑 DELETE HISTORY
  Future<void> _delete(int id) async {
    final ok = await HistoryService.deleteHistory(id);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Riwayat dihapus")),
      );
      setState(() {
        _future = _loadHistory();
      });
    }
  }

  /// 🔧 FIX URL (ANTI DOUBLE http://)
  String _fixUrl(String url) {
    if (url.startsWith("http")) return url;
    return "http://10.57.46.15:5000$url";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Analisis"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          /// 🔐 TOKEN HABIS / LOGOUT
          if (snapshot.hasError &&
              snapshot.error.toString().contains("LOGIN_REQUIRED")) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            });

            return const Center(child: Text("Silakan login kembali"));
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text("Belum ada riwayat"));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final h = items[index];
              final imageUrl = _fixUrl(h["image_url"]);

              return GestureDetector(
                onLongPress: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Hapus Riwayat"),
                      content:
                          const Text("Yakin ingin menghapus hasil ini?"),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Batal"),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text(
                            "Hapus",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    _delete(h["id"]);
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image,
                      size: 48,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
