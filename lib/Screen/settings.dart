import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login.dart';
import '../helper/api.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Fungsi logout
  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');

    // Tampilkan dialog berhasil logout
    showDialog(
      context: context,
      barrierDismissible: false, // tidak bisa ditutup dengan klik di luar
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Logout Berhasil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Anda telah berhasil logout dari aplikasi.',
          textAlign: TextAlign.justify,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // tutup dialog
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: Color(0xFF1E7D3E), // warna hijau KPI
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Modal Tentang Aplikasi
  void _showAboutApp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang Aplikasi'),
        content: const SingleChildScrollView(
          child: Text(
            'Aplikasi ini dibuat untuk memenuhi tugas magang. '
            'Ke depannya, aplikasi ini dapat dikembangkan lebih lanjut '
            'untuk menambah fitur dan kemudahan bagi pengguna.',
            textAlign: TextAlign.justify,
            style: TextStyle(fontSize: 15),
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Tutup'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Settings"),
        backgroundColor: const Color(0xFF1E7D3E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tombol Logout
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 20),

            // Menu Tentang Aplikasi
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("Tentang Aplikasi"),
              onTap: () => _showAboutApp(context),
            ),
          ],
        ),
      ),
    );
  }
}





 