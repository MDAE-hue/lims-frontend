import 'package:flutter/material.dart';
import '../../helper/api.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({Key? key}) : super(key: key);

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  List<User> _users = [];
  bool _initialized = false;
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

  void _openUserModal({User? user}) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: AddOrEditUserModal(user: user, onSuccess: _loadUsers),
      ),
    );
  }

  Future<void> _deleteUser(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi Hapus"),
        content: const Text("Yakin ingin menghapus user ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await API.users.delete(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User berhasil dihapus")),
        );
        _loadUsers();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal menghapus user: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
  centerTitle: true,
  title: const Text("Manajemen User"),
  backgroundColor: const Color(0xFF1E7D3E), // warna hijau KPI
  foregroundColor: Colors.white,           // teks dan ikon berwarna putih agar kontras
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
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      title: Text(u.name,
                          style: const TextStyle(color: Colors.black)),
                      subtitle: Text(
                        "${u.email ?? '-'}\nDept: ${u.departmentName ?? '-'}\nRole: ${u.roles?.join(', ') ?? '-'}",
                        style: const TextStyle(color: Colors.black87),
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon:
                                const Icon(Icons.edit, color: Colors.blueAccent),
                            onPressed: () => _openUserModal(user: u),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteUser(u.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openUserModal(),
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}

// ========================= MODAL TAMBAH / EDIT USER =========================
class AddOrEditUserModal extends StatefulWidget {
  final User? user;
  final VoidCallback onSuccess;
  const AddOrEditUserModal({Key? key, this.user, required this.onSuccess})
      : super(key: key);

  @override
  State<AddOrEditUserModal> createState() => _AddOrEditUserModalState();
}

class _AddOrEditUserModalState extends State<AddOrEditUserModal> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  List<dynamic> _departments = [];
  List<dynamic> _roles = [];
  int? _selectedDepartment;
  List<int> _selectedRoleIds = [];
  bool _loading = false;

  bool get isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();

    if (isEdit) {
      _emailCtrl.text = widget.user!.email ?? '';
      _nameCtrl.text = widget.user!.name;
      _selectedDepartment = widget.user!.departmentId;

      // Pastikan roles selalu integer
      _selectedRoleIds = widget.user!.rolesIds
              ?.map((e) => int.tryParse(e.toString()) ?? 0)
              .where((id) => id > 0)
              .toList() ??
          [];
    }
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
    // Pastikan payload aman
    final payload = {
      "email": _emailCtrl.text.trim(),
      "name": _nameCtrl.text.trim(),
      "department_id": _selectedDepartment ?? null,
      "roles": _selectedRoleIds.isNotEmpty ? _selectedRoleIds : [],
    };

    if (!isEdit) {
      payload["password"] = _passwordCtrl.text.trim();
    }

    if (isEdit) {
      await API.users.update(widget.user!.id, payload);
    } else {
      await API.users.create(payload);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit
              ? "✅ User berhasil diperbarui"
              : "✅ User berhasil ditambahkan"),
          backgroundColor: Colors.green,
        ),
      );
      widget.onSuccess();
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Gagal menyimpan user: $e"),
          backgroundColor: Colors.red,
        ),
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
                Text(
                  isEdit ? "Edit User" : "Tambah User",
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Email
                TextFormField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                // Nama
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: "Nama",
                    border:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                // Password (hanya saat tambah)
                if (!isEdit)
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Password",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    validator: (v) => v!.isEmpty ? "Password wajib diisi" : null,
                  ),
                if (!isEdit) const SizedBox(height: 12),

                // Dropdown Departemen
                DropdownButtonFormField<int>(
                  value: _selectedDepartment,
                  decoration: InputDecoration(
                    labelText: "Departemen",
                    border:
                        OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  items: _departments.map((d) {
                    return DropdownMenuItem<int>(
                      value: d['id'] is String
                          ? int.tryParse(d['id']) ?? 0
                          : d['id'],
                      child: Text(d['name']),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedDepartment = v),
                  validator: (v) => v == null ? "Pilih departemen" : null,
                ),
                const SizedBox(height: 16),

                // Roles (checkbox list)
                const Text("Roles",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView(
                    shrinkWrap: true,
                    children: _roles.map((r) {
                      final id = r['id'] is String
                          ? int.tryParse(r['id']) ?? 0
                          : r['id'];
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

                // Tombol aksi
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Batal"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.black, strokeWidth: 2),
                            )
                          : Text(isEdit ? "Perbarui" : "Simpan"),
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
