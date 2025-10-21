import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helper/api.dart';
import './tambahreport.dart';
import './detailreport.dart';
import './reviewreport.dart'; // pastikan ini import benar

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool loading = true;
  List<Report> reports = [];
  List<String> userRoles = [];

  bool hasRole(String role) => userRoles.contains(role);

  @override
  void initState() {
    super.initState();
    loadUserRoles();
    fetchReports();
  }

  Future<void> loadUserRoles() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    if (userString != null) {
      final userMap = jsonDecode(userString);
      final roles = userMap['roles'];
      if (roles != null && roles is List) {
        userRoles = roles.map((e) => e.toString()).toList();
      }
    }
    setState(() {});
  }

  Future<void> fetchReports() async {
    setState(() => loading = true);
    try {
      final data = await API.reports.list();
      setState(() => reports = data.cast<Report>());
    } catch (e) {
      print("Gagal ambil data report: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memuat data report")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> updateReportStatus(int reportId, int statusId) async {
    try {
      await API.reports.update(reportId, {"status_id": statusId});
      await fetchReports();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Status report berhasil diperbarui")),
      );
    } catch (e) {
      print("Gagal update status report: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memperbarui status report")),
      );
    }
  }

  Widget reportCard(Report report) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.noReport, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 6),
                Text("Requester: ${report.requestedByName}", style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text("Location: ${report.location ?? '-'}"),
                const SizedBox(height: 2),
                Text("Remark: ${report.remark ?? '-'}"),
                const SizedBox(height: 2),
                Text("Sampler: ${report.samplerName}"),
                Text("Analyst: ${report.analystName}"),
                const SizedBox(height: 8),

                // tombol Reject & Review → hanya Admin/Superintendent & status requested
                if (report.statusName.toLowerCase() == 'requested' &&
                    (hasRole('Admin') || hasRole('Superintendent')))
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Konfirmasi Penolakan'),
                              content: const Text('Apakah Anda yakin ingin menolak report ini?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Batal'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  child: const Text('Ya, Tolak'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await updateReportStatus(report.id, 7);
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Reject'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReportReviewScreen(report: report),
                            ),
                          );

                            // Jika result == true (berhasil simpan review), refresh data laporan
                            if (result == true) {
                            fetchReports(); // panggil ulang fungsi untuk ambil data terbaru
                            }

                        },

                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Review'),
                      ),
                    ],
                  ),

                const SizedBox(height: 8),

                // tombol View → SELALU MUNCUL
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReportDetailScreen(reportId: report.id),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('View'),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor(report.statusName),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                report.statusName,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
      appBar: AppBar(
  centerTitle: true,
  title: const Text("Report"),
  backgroundColor: const Color(0xFF1E7D3E), // warna hijau KPI
  foregroundColor: Colors.white,           // teks dan ikon berwarna putih agar kontras
),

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
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ReportAddScreen()),
          );
          if (result == true) {
            fetchReports();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
