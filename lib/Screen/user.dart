// user_screen.dart
import 'package:flutter/material.dart';
import '../helper/api.dart'; // pastikan ini API class yang sudah kamu buat

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  bool loading = true;
  List<User> users = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => loading = true);
    try {
      final data = await API.users.list(); // langsung ambil list User
      setState(() {
        users = data;
      });
    } catch (e) {
      print("Gagal ambil data user: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memuat data user")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Widget userCard(User user) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text("Email: ${user.email ?? '-'}"),
            Text("Department ID: ${user.departmentId ?? '-'}"),
            Text("Roles: ${user.roles?.join(', ') ?? '-'}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar User"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
              ? const Center(child: Text("Tidak ada user"))
              : RefreshIndicator(
                  onRefresh: fetchUsers,
                  child: ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) => userCard(users[index]),
                  ),
                ),
    );
  }
}
