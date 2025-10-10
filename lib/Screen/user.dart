import 'package:flutter/material.dart';
import '../../helper/api.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({Key? key}) : super(key: key);

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  List<User> _users = [];
  bool _initialized = false; // biar load cuma sekali
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _loadUsers();
      _initialized = true;
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final users = await API.users.list();
      setState(() => _users = users);
    } catch (e) {
      print("Gagal ambil users: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _openAddUserModal() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: AddUserModal(onSuccess: _loadUsers),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Daftar User"),
        backgroundColor: Colors.grey[200],
        foregroundColor: Colors.black,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: ListView.builder(
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final u = _users[index];
                  return Card(
                    color: Colors.grey[200],
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(u.name, style: const TextStyle(color: Colors.black)),
                      subtitle: Text(
                        "${u.email ?? '-'}\nDept: ${u.departmentName ?? '-'}\nRole: ${u.roles?.join(', ') ?? '-'}",
                        style: const TextStyle(color: Colors.black87),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddUserModal,
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}

// ========================= MODAL TAMBAH USER =========================
class AddUserModal extends StatefulWidget {
  final VoidCallback onSuccess;
  const AddUserModal({Key? key, required this.onSuccess}) : super(key: key);

  @override
  State<AddUserModal> createState() => _AddUserModalState();
}

class _AddUserModalState extends State<AddUserModal> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  List<dynamic> _departments = [];
  List<dynamic> _roles = [];
  int? _selectedDepartment;
  List<int> _selectedRoleIds = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try {
      final deps = await API.departments.list();
      final roles = await API.roles.list();
      setState(() {
        _departments = deps;
        _roles = roles;
      });
    } catch (e) {
      print("Gagal ambil data dropdown: $e");
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      await API.users.create({
        "email": _emailCtrl.text.trim(),
        "name": _nameCtrl.text.trim(),
        "password": _passwordCtrl.text,
        "department_id": _selectedDepartment,
        "roles": _selectedRoleIds, // kirim ID role ke backend
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User berhasil ditambahkan")),
        );
      }

      widget.onSuccess();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menambah user: $e")),
        );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Tambah User",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                // Nama
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: "Nama",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                // Password
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v!.isEmpty ? "Password wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                // Dropdown Departemen
                DropdownButtonFormField<int>(
                  value: _selectedDepartment,
                  decoration: InputDecoration(
                    labelText: "Departemen",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _departments.map((d) {
                    return DropdownMenuItem<int>(
                      value: d['id'],
                      child: Text(d['name']),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedDepartment = v),
                  validator: (v) => v == null ? "Pilih departemen" : null,
                ),
                const SizedBox(height: 16),

                // Daftar Role
                const Text("Roles", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView(
                    shrinkWrap: true,
                    children: _roles.map((r) {
                      final id = r['id'];
                      final name = r['name'];
                      return CheckboxListTile(
                        value: _selectedRoleIds.contains(id),
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              _selectedRoleIds.add(id);
                            } else {
                              _selectedRoleIds.remove(id);
                            }
                          });
                        },
                        title: Text(name),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Colors.amber,
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Tombol Batal
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Batal"),
                    ),
                    const SizedBox(width: 8),

                    // Tombol Simpan
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                            )
                          : const Text("Simpan"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
