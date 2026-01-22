import 'package:flutter/material.dart';
import '../services/comment_service.dart';
import '../services/auth_service.dart';

import 'upload_page.dart';
import 'map_page.dart';
import 'tips_page.dart';
import 'setting_page.dart';
import 'comment_page.dart';
import 'chatbot_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _tabIndex = 0;
  bool loading = true;
  bool welcomeShown = false;

  List<Map<String, dynamic>> comments = [];
  String username = "Guest";

  @override
  void initState() {
    super.initState();
    loadUser();
    loadComments();
  }

  Future<void> loadUser() async {
    final loggedIn = await AuthService.isLoggedIn();
    if (!loggedIn) return;

    final name = await AuthService.getUsername();
    if (name != null && name.isNotEmpty) {
      setState(() {
        username = name;
      });
    }
  }

  Future<void> loadComments() async {
    final data = await CommentService.getComments();
    setState(() {
      comments = data;
      loading = false;
    });
  }

  // ================= FEATURE ICON =================
  Widget _featureIcon({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // ================= HOME CONTENT =================
  Widget _homeContent(BuildContext context) {
    if (!welcomeShown && username != "Guest") {
      welcomeShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("👋 Selamat Datang, $username"),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      });
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),

          // ===== FEATURE MENU =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _featureIcon(
                  icon: Icons.camera_alt,
                  label: "Analisis Kuku",
                  color: Colors.pink,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const UploadPage()),
                  ),
                ),
                _featureIcon(
                  icon: Icons.map,
                  label: "Salon",
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MapPage()),
                  ),
                ),
                _featureIcon(
                  icon: Icons.lightbulb,
                  label: "Tips",
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TipsPage()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ===== COMMENT HEADER =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Komentar Terbaru",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () async {
                    final loggedIn = await AuthService.isLoggedIn();
                    if (!loggedIn) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Login untuk memberi komentar"),
                        ),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CommentPage()),
                    ).then((_) => loadComments());
                  },
                  child: Column(
                    children: const [
                      Icon(Icons.comment, color: Colors.orange),
                      SizedBox(height: 2),
                      Text("Komentar", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ===== COMMENT LIST =====
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : comments.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text("Belum ada komentar"),
                      )
                    : Column(
                        children: comments.take(3).map((c) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFE8DEF8),
                                child: Icon(Icons.person,
                                    color: Colors.deepPurple),
                              ),
                              title: Text(
                                c["username"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(c["content"]),
                            ),
                          );
                        }).toList(),
                      ),
          ),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ================= MAIN =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF1F6),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(26),
                  bottomRight: Radius.circular(26),
                ),
              ),
              child: const Text(
                "Nail Beauty",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink,
                ),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _tabIndex,
              children: [
                _homeContent(context),
                const SettingPage(),
              ],
            ),
          ),
        ],
      ),

      // ================= FLOATING CHAT BUTTON =================
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: Colors.pink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChatbotPage(),
              ),
            );
          },
          child: const Icon(Icons.chat_bubble_rounded,
              color: Colors.white),
        ),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        selectedItemColor: Colors.pink,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: "Setting"),
        ],
      ),
    );
  }
}
