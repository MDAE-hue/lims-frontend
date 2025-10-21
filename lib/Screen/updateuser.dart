import 'package:flutter/material.dart';
import '../../helper/api.dart';

class EditUserScreen extends StatefulWidget {
  final int userId;
  const EditUserScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  List<dynamic> _departments = [];
  List<dynamic> _roles = [];
  int? _selectedDepartment;
  List<int> _selectedRoleIds = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
    _loadUser();
  }

  Future<void> _loadDropdownData() async {
    try {
      final deps = await API.departments.list();
      final roles = await API.roles.list();
      setState(() {
        _departments = deps ?? [];
        _roles = roles ?? [];
      });
    } catch (e) {
      print("Gagal ambil data dropdown: $e");
    }
  }

 Future<void> _loadUser() async {
  setState(() => _loading = true);
  try {
    final user = await API.users.detail(widget.userId);
    if (user != null) {
      _emailCtrl.text = user.email ?? '';
      _nameCtrl.text = user.name ?? '';
      _selectedDepartment = user.departmentId;
      _selectedRoleIds = user.rolesIds ?? [];
    }
  } catch (e) {
    print("Gagal ambil data user: $e");
  } finally {
    setState(() => _loading = false);
  }
}


  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final payload = {
  "email": _emailCtrl.text.trim(),
  "name": _nameCtrl.text.trim(),
  "department_id": _selectedDepartment,
  "roles": _selectedRoleIds,
};


      await API.users.update(widget.userId, payload);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ User berhasil diperbarui"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Gagal memperbarui user: $e"),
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
      appBar:
          AppBar(title: const Text("Edit User"), backgroundColor: Colors.green),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(labelText: "Email"),
                      validator: (v) => v == null || v.isEmpty
                          ? "Email wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: "Nama"),
                      validator: (v) => v == null || v.isEmpty
                          ? "Nama wajib diisi"
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: _selectedDepartment,
                      decoration:
                          const InputDecoration(labelText: "Departemen"),
                      items: _departments.map((d) {
                        final id = d['id'] is String
                            ? int.tryParse(d['id'])
                            : d['id'];
                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text(d['name'] ?? ''),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedDepartment = v),
                    ),
                    const SizedBox(height: 12),
                    const Text("Roles"),
                    ..._roles.map((r) {
                      final id = r['id'] is String
                          ? int.tryParse(r['id'])
                          : r['id'];
                      return CheckboxListTile(
                        value: id != null && _selectedRoleIds.contains(id),
                        onChanged: (checked) {
                          if (id == null) return;
                          setState(() {
                            if (checked == true) _selectedRoleIds.add(id);
                            else _selectedRoleIds.remove(id);
                          });
                        },
                        title: Text(r['name'] ?? ''),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Perbarui"),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
