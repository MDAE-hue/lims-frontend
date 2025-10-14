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
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: _getStatusColor(status),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) =>
                    Divider(color: Colors.grey.shade200, height: 1),
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final r = reports[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: Icon(
                        Icons.assignment,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    title: Text(
                      r.noReport,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.person,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Sampler: ${r.samplerName}",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Analyst: ${r.analystName}",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.label_important,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Status:",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 4),
                            _buildStatusChip(r.statusName),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LabTaskDetailScreen(reportId:r.id,role: role),
                        ),
                      );
                    },
                  );
                },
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