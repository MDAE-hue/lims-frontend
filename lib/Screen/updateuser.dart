import 'package:flutter/material.dart';
import '../helper/api.dart'; // sesuaikan path
import '../helper/api.dart' as api;

class EditUserScreen extends StatefulWidget {
  final User user;
  const EditUserScreen({super.key, required this.user});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _npkCtrl = TextEditingController();
  final TextEditingController _jobCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  int? _selectedDepartment;
  int? _selectedSuperior;
  List<int> _selectedRoleIds = [];

  List<LookupItem> _departments = [];
  List<User> _superiors = [];
  List<LookupItem> _roles = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Set nilai awal dari user
      _nameCtrl.text = widget.user.name;
      _emailCtrl.text = widget.user.email ?? '';

      _selectedDepartment = widget.user.departmentId;

      _selectedRoleIds = List<int>.from(widget.user.rolesIds);

      // Ambil dropdown
      final depts = await API.departments.list();
      final roles = await API.roles.list();
      final superiors = await API.users.list();

      setState(() {
        _departments = depts;
        _roles = roles;
        _superiors = superiors;
        loading = false;
      });
    } catch (e) {
      print("Gagal load data: $e");
      setState(() => loading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final body = {
      'name': _nameCtrl.text,
      'email': _emailCtrl.text,
      'npk': int.tryParse(_npkCtrl.text),
      'job_title': _jobCtrl.text,
      'password': _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text,
      'department_id': _selectedDepartment,
      'superior_id': _selectedSuperior,
      'roles': _selectedRoleIds,
    };

    try {
      await API.users.update(widget.user.id, body);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("User berhasil diupdate")));
      Navigator.pop(context, true);
    } catch (e) {
      print("Gagal update user: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Gagal update user")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: Text("Edit User")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: "Nama"),
                validator: (v) => v!.isEmpty ? "Nama wajib diisi" : null,
              ),
              TextFormField(
                controller: _emailCtrl,
                decoration: InputDecoration(labelText: "Email"),
                validator: (v) => v!.isEmpty ? "Email wajib diisi" : null,
              ),
              TextFormField(
                controller: _npkCtrl,
                decoration: InputDecoration(labelText: "NPK"),
              ),
              TextFormField(
                controller: _jobCtrl,
                decoration: InputDecoration(labelText: "Job Title"),
              ),
              TextFormField(
                controller: _passwordCtrl,
                decoration: InputDecoration(labelText: "Password (kosongkan jika tidak ingin diubah)"),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedDepartment,
                decoration: InputDecoration(labelText: "Department"),
                items: _departments
                    .map((d) => DropdownMenuItem<int>(
                          value: d.id,
                          child: Text(d.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedDepartment = v),
              ),
              DropdownButtonFormField<int>(
                value: _selectedSuperior,
                decoration: InputDecoration(labelText: "Superior"),
                items: _superiors
                    .map((u) => DropdownMenuItem<int>(
                          value: u.id,
                          child: Text(u.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedSuperior = v),
              ),
              const SizedBox(height: 16),
              Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Roles", style: TextStyle(fontWeight: FontWeight.bold))),
              ..._roles.map((role) {
                final selected = _selectedRoleIds.contains(role.id);
                return CheckboxListTile(
                  title: Text(role.name),
                  value: selected,
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) _selectedRoleIds.add(role.id);
                      else _selectedRoleIds.remove(role.id);
                    });
                  },
                );
              }).toList(),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _submit, child: Text("Update User")),
            ],
          ),
        ),
      ),
    );
  }
}
