// report_screen.dart
import 'package:flutter/material.dart';
import '../helper/api.dart'; // pastikan ini API class yang sudah dibuat

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool loading = true;
  List<Report> reports = [];

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    setState(() => loading = true);
    try {
      final data = await API.reports.list(); // langsung ambil list Report
      setState(() {
        reports = data;
      });
    } catch (e) {
      print("Gagal ambil data report: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memuat data report")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Widget reportCard(Report report) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report.noReport ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text("Requester: ${report.requestedByName ?? '-'}"),
            Text("Location: ${report.location ?? '-'}"),
            Text("Remark: ${report.remark ?? '-'}"),
            Text("Status: ${report.status ?? '-'}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daftar Report")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
              ? const Center(child: Text("Tidak ada report"))
              : RefreshIndicator(
                  onRefresh: fetchReports,
                  child: ListView.builder(
                    itemCount: reports.length,
                    itemBuilder: (context, index) => reportCard(reports[index]),
                  ),
                ),
    );
  }
}
