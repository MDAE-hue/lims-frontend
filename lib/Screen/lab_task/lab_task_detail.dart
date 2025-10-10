import 'package:flutter/material.dart';

class LabTaskDetailScreen extends StatelessWidget {
  final String taskName;
  const LabTaskDetailScreen({super.key, required this.taskName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(taskName)),
      body: Center(
        child: Text('Detail untuk $taskName'),
      ),
    );
  }
}
