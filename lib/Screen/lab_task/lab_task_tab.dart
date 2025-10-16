import 'package:flutter/material.dart';
import 'lab_task_detail.dart';
import '../../helper/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LabTaskTab extends StatefulWidget {
  final int roleId;
  const LabTaskTab({super.key, required this.roleId});

  @override
  State<LabTaskTab> createState() => _LabTaskTabState();
}

class _LabTaskTabState extends State<LabTaskTab> {
  bool loading = false;

  List<Report> samplerReports = [];
  List<Report> analystReports = [];

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
  setState(() => loading = true);
  try {
    final prefs = await SharedPreferences.getInstance();
    final currentUserName = prefs.getString('name');

    debugPrint("prefs keys: ${prefs.getKeys()}");
    debugPrint("currentUserName: $currentUserName");

    final allReports = await API.reports.list();

    // Reset list
    samplerReports = [];
    analystReports = [];

    if (widget.roleId == 4) {
  // ✅ Jika admin, hanya tampilkan report yang sudah punya sampler dan analyst
  final filteredReports = allReports.where((r) =>
      (r.samplerName != '-' && r.samplerName.trim().isNotEmpty) &&
      (r.analystName != '-' && r.analystName.trim().isNotEmpty)
  ).toList();

  samplerReports = filteredReports;
  analystReports = filteredReports;
}
 else {
      // ✅ Jika bukan admin, tampilkan hanya report yang berkaitan dengan user
      for (var report in allReports) {
        if (report.samplerName == currentUserName ||
            report.analystName == currentUserName) {
          samplerReports.add(report);
          analystReports.add(report);
        }
      }
    }
  } catch (e) {
    debugPrint("Error fetch reports: $e");
  } finally {
    setState(() => loading = false);
  }
}


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.shade600;
      case 'in progress':
        return Colors.orange.shade600;
      case 'rejected':
        return Colors.red.shade600;
      case 'pending':
      default:
        return Colors.grey.shade500;
    }
  }

Widget _buildStatusChip(String status) {
  return Chip(
    label: Text(
      status,
      style: const TextStyle(color: Colors.white, fontSize: 10), // 🔹 diperkecil
    ),
    backgroundColor: _getStatusColor(status),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0), // 🔹 lebih kecil dan rapat
    visualDensity: VisualDensity.compact,
  );
}


  Widget _buildCard(String title, List<Report> reports, String role) {
  return AnimatedContainer(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.shade300,
          offset: const Offset(0, 3),
          blurRadius: 6,
        ),
      ],
    ),
    child: Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        initiallyExpanded: true,
        collapsedBackgroundColor: Colors.grey.shade100,
        iconColor: Colors.blueGrey.shade700,
        collapsedIconColor: Colors.blueGrey.shade500,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        children: [
          if (reports.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Tidak ada laporan yang tersedia.'),
            )
          else
            Padding(
              padding: const EdgeInsets.all(12.0), // 🔹 jarak luar di dalam card
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 12), // 🔹 jarak antar item laporan
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final r = reports[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LabTaskDetailScreen(reportId: r.id, role: role),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 🔹 No Report
                          Row(
                            children: [
                              const Icon(Icons.assignment, size: 18, color: Colors.blueGrey),
                              const SizedBox(width: 6),
                              Text(
                                r.noReport,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 🔹 Sampler Info
                          Row(
                            children: [
                              const Icon(Icons.person, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                "Sampler: ${r.samplerName}",
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 6),

                          // 🔹 Analyst Info
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                "Analyst: ${r.analystName}",
                                style: TextStyle(
                                  color: Colors.grey.shade800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 🔹 Status
                          Row(
                            children: [
                              const Icon(Icons.label_important, size: 15, color: Colors.grey),
                              const SizedBox(width: 6),
                              const Text(
                                "Status:",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 6),
                              _buildStatusChip(r.statusName),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Lab Task'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(243, 71, 210, 25),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchReports,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _buildCard("Sampler Task", samplerReports, "Sampler"),
                    _buildCard("Analyst Task", analystReports, "Analyst"),
                  ],
                ),
              ),
            ),
    );
  }
}