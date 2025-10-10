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
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // No Report
                Text(
                  report.noReport ?? '-',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 6),

                // Requester
                Text(
                  "Requester: ${report.requestedByName ?? '-'}",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),

                // Location
                Text("Location: ${report.location ?? '-'}"),
                const SizedBox(height: 2),

                // Remark
                Text("Remark: ${report.remark ?? '-'}"),
                const SizedBox(height: 2),

                // Sampler & Analyst (ambil dari raw atau relasi)
                Text("Sampler: ${report.raw?['sampler_name'] ?? '-'}"),
                Text("Analyst: ${report.raw?['analyst_name'] ?? '-'}"),
              ],
            ),
          ),

          // Badge status di pojok kanan atas
          // Badge status
Positioned(
  top: 8,
  right: 8,
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: _statusColor(report.statusName), // warna sesuai status
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      report.statusName,
      style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold),
    ),
  ),
),

        ],
      ),
    );
  }

  // Fungsi bantu untuk warna badge status
  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'in progress':
        return Colors.orange;
      case 'closed':
        return Colors.grey;
      case 'rejected':
        return Colors.red;
      case 'requested':
        return Colors.green;
      default:
        return Colors.yellow;
    }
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
                    itemBuilder: (context, index) =>
                        reportCard(reports[index]),
                  ),
                ),
    );
  }
}
