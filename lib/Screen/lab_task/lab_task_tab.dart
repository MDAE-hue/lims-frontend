// lab_task_tab.dart
import 'package:flutter/material.dart';
import 'lab_task_detail.dart';

class LabTaskTab extends StatelessWidget {
  final int roleId;
  const LabTaskTab({super.key, required this.roleId});

  @override
  Widget build(BuildContext context) {
    // Untuk Admin tampilkan sub-menu floating
    if (roleId == 4) {
      return Scaffold(
        body: Center(child: Text('Lab Task Admin')),
        floatingActionButton: FloatingActionButton(
          child: const Icon(Icons.add_task),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Pilih Role Lab Task'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      child: const Text('Sampler'),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LabTaskDetailScreen(role: 'Sampler')),
                        );
                      },
                    ),
                    ElevatedButton(
                      child: const Text('Analyst'),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LabTaskDetailScreen(role: 'Analyst')),
                        );
                      },
                    ),
                    ElevatedButton(
                      child: const Text('Superintendent'),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const LabTaskDetailScreen(role: 'Superintendent')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    // Untuk role selain Admin, tampilkan normal
    return Scaffold(
      body: Center(child: Text('Lab Task Tab - Role $roleId')),
    );
  }
}

// lab_task_detail_screen.dart

class LabTaskDetailScreen extends StatelessWidget {
  final String role;
  const LabTaskDetailScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lab Task - $role')),
      body: Center(child: Text('Daftar Lab Task untuk $role')),
    );
  }
}
