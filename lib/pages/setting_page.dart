import 'package:flutter/material.dart';
import '../auth/login_page.dart';
import '../services/auth_service.dart';
import '../services/google_auth_service.dart';
import 'history_page.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Apakah Anda yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () async {
              await GoogleAuthService.logout();
              await AuthService.logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (_) => false,
              );
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        /// PROFILE
        FutureBuilder<String?>(
          future: AuthService.getUsername(),
          builder: (context, snapshot) {
            final username = snapshot.data ?? "Guest";

            return Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.pinkAccent,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Pengguna Aplikasi",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),
        const Divider(),

        /// HISTORY
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text("Riwayat Analisis"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryPage()),
            );
          },
        ),

        const Divider(),

        /// LOGOUT
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Logout"),
          onTap: () => _showLogoutDialog(context),
        ),
      ],
    );
  }
}
