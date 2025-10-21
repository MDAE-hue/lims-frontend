import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Screen/tabs.dart';
import '../helper/api.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool loading = false;

void handleLogin() async {
  final email = emailController.text.trim();
  final password = passwordController.text.trim();

  // ✅ Validasi input di sisi client
  if (email.isEmpty && password.isEmpty) {
    _showErrorDialog("Isi email dan password dulu!");
    return;
  } else if (email.isEmpty) {
    _showErrorDialog("Isi email dulu!");
    return;
  } else if (password.isEmpty) {
    _showErrorDialog("Isi password dulu!");
    return;
  }

  // ✅ Validasi format email sederhana
  final emailValid = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  if (!emailValid) {
    _showErrorDialog("Format email tidak valid!");
    return;
  }

  // ✅ Validasi panjang password minimal
  if (password.length < 6) {
    _showErrorDialog("Password minimal 6 karakter!");
    return;
  }

  setState(() => loading = true);

  try {
    final response = await API.auth.login(email, password);
    final statusCode = response['status'] ?? 200;
    final message = (response['message'] ?? "").toString().toLowerCase();

    // ✅ Tangani semua jenis error
    if (statusCode == 422) {
      if (response['email'] != null) {
        _showErrorDialog(response['email'][0]);
      } else if (response['password'] != null) {
        _showErrorDialog(response['password'][0]);
      } else {
        _showErrorDialog("Input tidak valid. Periksa kembali email dan password.");
      }
      return;
    }

    if (statusCode == 401) {
      // ✅ Coba bedakan antara "password salah" dan "akun tidak terdaftar"
      if (message.contains("invalid password") ||
          message.contains("invalid credentials") ||
          message.contains("unauthorized")) {
        _showErrorDialog("Password salah!");
      } else {
        _showErrorDialog("Akun tidak terdaftar!");
      }
      return;
    }

    if (statusCode == 404) {
      _showErrorDialog("Akun tidak terdaftar!");
      return;
    }

    if (statusCode == 500) {
      _showErrorDialog("Terjadi kesalahan pada server.");
      return;
    }

    // ✅ Kalau token & user null → gagal login
    final token = response['token'];
    final user = response['user'];

    if (token == null || user == null) {
      if (message.contains("invalid") || message.contains("unauthorized")) {
        _showErrorDialog("Password salah!");
      } else {
        _showErrorDialog("Akun tidak terdaftar!");
      }
      return;
    }

    // ✅ Simpan data user di SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
    await prefs.setString("user", jsonEncode(user));
    await prefs.setInt("userId", user['id']);
    await prefs.setString("name", user['name']);

    final roles = user['roles'] is List ? List<String>.from(user['roles']) : [];

    int roleId = 5;
    if (roles.contains("Admin")) {
      roleId = 4;
    } else if (roles.contains("Manager")) {
      roleId = 6;
    } else if (roles.contains("Superintendent")) {
      roleId = 3;
    } else if (roles.contains("Sampler")) {
      roleId = 1;
    } else if (roles.contains("Analyst")) {
      roleId = 2;
    }

    await prefs.setInt("roleId", roleId);

    debugPrint("🧭 Login sukses: ${user['name']} sebagai roleId $roleId (${roles.join(', ')})");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => TabsScreen(roleId: roleId)),
    );
  } catch (e) {
    debugPrint("❌ Login error: $e");
    final error = e.toString().toLowerCase();

    if (error.contains("422")) {
      _showErrorDialog("Format email tidak valid!");
    } else if (error.contains("401")) {
      if (error.contains("invalid password") ||
          error.contains("invalid credentials") ||
          error.contains("unauthorized")) {
        _showErrorDialog("Password salah!");
      } else {
        _showErrorDialog("Akun tidak terdaftar!");
      }
    } else if (error.contains("404")) {
      _showErrorDialog("Akun tidak terdaftar!");
    } else if (error.contains("500")) {
      _showErrorDialog("Terjadi kesalahan pada server.");
    } else {
      _showErrorDialog("Tidak bisa terhubung ke server.");
    }
  } finally {
    setState(() => loading = false);
  }
}

void _showErrorDialog(String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Error"),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        ),
      ],
    ),
  );
}





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  "LIMS",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Login",
                  style: TextStyle(fontSize: 24, color: Colors.grey[600]),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF9FAFB),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: loading ? null : handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Login",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
