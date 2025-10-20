import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../helper/api.dart';
import 'dart:math';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool loading = true;

  Map<String, dynamic> stats = {};
  List<Report> reports = [];

  List<String> statusLabels = [
    'Requested',
    'In Progress',
    'Pending Review',
    'Revision',
    'Pending Acknowledge',
    'Closed',
    'Rejected',
  ];

  List<Color> baseColors = [
    Colors.blue,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.indigo,
    Colors.teal,
    Colors.red,
  ];

  List<double> pieData = [];
  List<List<double>> weeklyData = [];
  List<List<double>> monthlyData = [];

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => loading = true);
    try {
      // Ambil data statistik dan daftar laporan
      final reportStats = await API.reports.getReportStats();
      final reportList = await API.reports.list();

      stats = reportStats;
      reports = reportList;

      // Data Pie Chart
      pieData = [
        (stats['requested'] ?? 0).toDouble(),
        (stats['in_progress'] ?? 0).toDouble(),
        (stats['pending_review'] ?? 0).toDouble(),
        (stats['revision'] ?? 0).toDouble(),
        (stats['pending_acknowledge'] ?? 0).toDouble(),
        (stats['closed'] ?? 0).toDouble(),
        (stats['rejected'] ?? 0).toDouble(),
      ];

      // Hitung data mingguan & bulanan dari createdAt
      weeklyData = _calculateWeeklyData();
      monthlyData = _calculateMonthlyData();

      setState(() => loading = false);
    } catch (e) {
      print("Error fetching dashboard: $e");
      setState(() => loading = false);
    }
  }

  // 🧮 Hitung data mingguan
  List<List<double>> _calculateWeeklyData() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));

    // List 7 hari terakhir
    List<DateTime> weekDays = List.generate(7, (i) => weekAgo.add(Duration(days: i)));

    // Buat list kosong untuk tiap status
    List<List<double>> weekly = List.generate(statusLabels.length, (_) => List.filled(7, 0));

    for (var report in reports) {
      if (report.createdAt == null) continue;
      for (int i = 0; i < 7; i++) {
        if (_isSameDay(report.createdAt!, weekDays[i])) {
          final statusName = report.statusName.toLowerCase();
          final idx = _getStatusIndex(statusName);
          if (idx != -1) weekly[idx][i]++;
        }
      }
    }

    return weekly;
  }

  // 🧮 Hitung data bulanan (Jan–Des)
  List<List<double>> _calculateMonthlyData() {
    final year = DateTime.now().year;
    List<List<double>> monthly = List.generate(statusLabels.length, (_) => List.filled(12, 0));

    for (var report in reports) {
      if (report.createdAt == null) continue;
      if (report.createdAt!.year != year) continue;

      final monthIdx = report.createdAt!.month - 1;
      final statusName = report.statusName.toLowerCase();
      final idx = _getStatusIndex(statusName);
      if (idx != -1) monthly[idx][monthIdx]++;
    }

    return monthly;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _getStatusIndex(String statusName) {
    for (int i = 0; i < statusLabels.length; i++) {
      if (statusLabels[i].toLowerCase().replaceAll(' ', '_') == statusName.replaceAll(' ', '_')) {
        return i;
      }
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  centerTitle: true,
  title: const Text("Dashboard"),
  backgroundColor: const Color(0xFF1E7D3E), // warna hijau KPI
  foregroundColor: Colors.white,           // teks dan ikon berwarna putih agar kontras
),

      backgroundColor: Colors.grey.shade100,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildStatusCards(stats),
                    const SizedBox(height: 20),
                    _buildPieChartCard(statusLabels, baseColors, pieData),
                    const SizedBox(height: 20),
                    _buildLineChartCard(
                      title: "Perkembangan Mingguan",
                      labels: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
                      data: weeklyData,
                      baseColors: baseColors,
                      statusLabels: statusLabels,
                    ),
                    const SizedBox(height: 20),
                    _buildLineChartCard(
                      title: "Perkembangan Bulanan",
                      labels: const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'],
                      data: monthlyData,
                      baseColors: baseColors,
                      statusLabels: statusLabels,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // 🧩 STATUS CARDS
  Widget _buildStatusCards(Map<String, dynamic> stats) {
    final items = [
      {"label": "Total", "value": stats['total'] ?? 0, "color": Colors.indigo},
      {"label": "Requested", "value": stats['requested'] ?? 0, "color": Colors.blue},
      {"label": "In Progress", "value": stats['in_progress'] ?? 0, "color": Colors.orange},
      {"label": "Pending Review", "value": stats['pending_review'] ?? 0, "color": Colors.green},
      {"label": "Revision", "value": stats['revision'] ?? 0, "color": Colors.purple},
      {"label": "Pending Ack.", "value": stats['pending_acknowledge'] ?? 0, "color": Colors.teal},
      {"label": "Closed", "value": stats['closed'] ?? 0, "color": Colors.grey},
      {"label": "Rejected", "value": stats['rejected'] ?? 0, "color": Colors.red},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 2.4, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          color: (item['color'] as Color).withOpacity(0.1),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: item['color'] as Color,
                  radius: 20,
                  child: Text(
                    item['value'].toString(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item['label'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 🥧 PIE CHART
  Widget _buildPieChartCard(List<String> labels, List<Color> colors, List<double> values) {
    if (values.isEmpty) return const Center(child: Text("No data available"));

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Distribusi Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: List.generate(labels.length, (i) {
                    return PieChartSectionData(
                      value: values[i],
                      color: colors[i].withOpacity(0.9),
                      title: '',
                      radius: 60,
                      gradient: LinearGradient(
                        colors: [colors[i].withOpacity(0.9), colors[i].withOpacity(0.5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    );
                  }),
                  borderData: FlBorderData(show: false),
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: List.generate(labels.length, (i) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text(labels[i], style: const TextStyle(fontSize: 12)),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 📈 LINE CHART
  Widget _buildLineChartCard({
    required String title,
    required List<String> labels,
    required List<List<double>> data,
    required List<Color> baseColors,
    required List<String> statusLabels,
  }) {
    if (data.isEmpty) return const Center(child: Text("No data available"));

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          int index = value.toInt();
                          if (index >= 0 && index < labels.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(labels[index], style: const TextStyle(fontSize: 10)),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  lineBarsData: List.generate(statusLabels.length, (i) {
                    final color = baseColors[i];
                    return LineChartBarData(
                      isCurved: true,
                      gradient: LinearGradient(
                        colors: [color.withOpacity(0.9), color.withOpacity(0.5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: true, color: color.withOpacity(0.15)),
                      spots: List.generate(data[i].length, (j) => FlSpot(j.toDouble(), data[i][j])),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
