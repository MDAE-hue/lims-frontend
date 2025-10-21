import 'package:flutter/material.dart';
import '../../helper/api.dart'; // pakai LookupItem dari sini

// ================= AddUserScreen =================
class AddUserScreen extends StatefulWidget {
  const AddUserScreen({Key? key}) : super(key: key);

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  List<LookupItem> _departments = [];
  List<LookupItem> _roles = [];
  String? _selectedDepartment; // pakai String
  List<String> _selectedRoleIds = []; // pakai String
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try {
      // Ambil departemen dari singleton API
      final deps = await API.departments.list();

      // Ambil role dari singleton API
      final rolesData = await API.roles.list();
      final roles = rolesData.map<LookupItem>((e) {
        if (e is LookupItem) return e;
        return LookupItem.fromJson(e);
      }).toList();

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
      final payload = {
        "email": _emailCtrl.text.trim(),
        "name": _nameCtrl.text.trim(),
        "password": _passwordCtrl.text.trim(),
        "department_id": _selectedDepartment,       // string sesuai backend
        "roles": _selectedRoleIds,                  // list string sesuai backend
      };

      await API.users.create(payload);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ User berhasil ditambahkan"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Gagal menambahkan user: $e"),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah User"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Email
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              // Nama
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              // Password
              TextFormField(
                controller: _passwordCtrl,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
                validator: (v) => v!.isEmpty ? "Password wajib diisi" : null,
              ),
              const SizedBox(height: 12),

              // Dropdown Departemen
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                decoration: const InputDecoration(labelText: "Departemen"),
                items: _departments.map((d) {
                  return DropdownMenuItem<String>(
                    value: d.id.toString(), // pakai string
                    child: Text(d.name),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedDepartment = v),
                validator: (v) => v == null ? "Pilih departemen" : null,
              ),
              const SizedBox(height: 12),

              // Roles Checkbox
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Roles",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ..._roles.map((r) {
                final roleIdStr = r.id.toString();
                return CheckboxListTile(
                  value: _selectedRoleIds.contains(roleIdStr),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selectedRoleIds.add(roleIdStr);
                      } else {
                        _selectedRoleIds.remove(roleIdStr);
                      }
                    });
                  },
                  title: Text(r.name),
                );
              }).toList(),
              const SizedBox(height: 20),

              // Tombol Simpan
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Simpan"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
