import 'package:flutter/material.dart';
import '../helper/api.dart';

class ReportReviewScreen extends StatefulWidget {
  final Report report;
  const ReportReviewScreen({super.key, required this.report});

  @override
  State<ReportReviewScreen> createState() => _ReportReviewScreenState();
}

class _ReportReviewScreenState extends State<ReportReviewScreen> {
  bool _saving = false;
  bool _loading = false;
  List<User> _samplers = [];
  List<User> _analysts = [];
  User? _selectedSampler;
  User? _selectedAnalyst;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final users = await API.users.list();
      setState(() {
        _samplers =
            users.where((u) => u.roles?.contains("Sampler") ?? false).toList();
        _analysts =
            users.where((u) => u.roles?.contains("Analyst") ?? false).toList();
      });
    } catch (e) {
      print("Gagal load user: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _submitReview() async {
    if (_selectedSampler == null || _selectedAnalyst == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih Sampler dan Analyst terlebih dahulu")),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await API.reports.update(widget.report.id, {
        "sampler_id": _selectedSampler!.id.toString(),
        "analyst_id": _selectedAnalyst!.id.toString(),
        "status_id": "2", // misal 'In Progress' setelah direview
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report berhasil direview")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      print("Gagal review: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menyimpan review")),
      );
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Review ${widget.report.noReport ?? ''}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<User>(
              value: _selectedSampler,
              items: _samplers
                  .map((u) => DropdownMenuItem(
                        value: u,
                        child: Text(u.name ?? "Tanpa nama"),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedSampler = val),
              decoration: const InputDecoration(labelText: "Pilih Sampler"),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<User>(
              value: _selectedAnalyst,
              items: _analysts
                  .map((u) => DropdownMenuItem(
                        value: u,
                        child: Text(u.name ?? "Tanpa nama"),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _selectedAnalyst = val),
              decoration: const InputDecoration(labelText: "Pilih Analyst"),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saving ? null : _submitReview,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Simpan Review"),
            )
          ],
        ),
      ),
    );
  }
}
