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
      final reportStats = await API.reports.getReportStats();
      final reportList = await API.reports.list();

      stats = reportStats;
      reports = reportList;

      pieData = [
        (stats['requested'] ?? 0).toDouble(),
        (stats['in_progress'] ?? 0).toDouble(),
        (stats['pending_review'] ?? 0).toDouble(),
        (stats['revision'] ?? 0).toDouble(),
        (stats['pending_acknowledge'] ?? 0).toDouble(),
        (stats['closed'] ?? 0).toDouble(),
        (stats['rejected'] ?? 0).toDouble(),
      ];

      weeklyData = _calculateWeeklyData();
      monthlyData = _calculateMonthlyData();

      setState(() => loading = false);
    } catch (e) {
      print("Error fetching dashboard: $e");
      setState(() => loading = false);
    }
  }

  List<List<double>> _calculateWeeklyData() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));
    List<DateTime> weekDays = List.generate(7, (i) => weekAgo.add(Duration(days: i)));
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
      if (statusLabels[i].toLowerCase().replaceAll(' ', '_') ==
          statusName.replaceAll(' ', '_')) {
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
        backgroundColor: const Color(0xFF1E7D3E),
        foregroundColor: Colors.white,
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
                      labels: const [
                        'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
                        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
                      ],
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

  // --------------------------
  // STATUS CARDS (DEF)
  // --------------------------
  Widget _buildStatusCards(Map<String, dynamic> stats) {
    final items = [
      {
        "label": "Total",
        "value": stats['total'] ?? 0,
        "color": Colors.indigo,
        "detail": "Total laporan yang dibuat selama ini adalah"
      },
      {
        "label": "Requested",
        "value": stats['requested'] ?? 0,
        "color": Colors.blue,
        "detail": "Jumlah laporan yang diminta saat ini adalah"
      },
      {
        "label": "In Progress",
        "value": stats['in_progress'] ?? 0,
        "color": Colors.orange,
        "detail": "Jumlah laporan yang sedang diproses adalah"
      },
      {
        "label": "Pending Review",
        "value": stats['pending_review'] ?? 0,
        "color": Colors.green,
        "detail": "Jumlah laporan yang menunggu review adalah"
      },
      {
        "label": "Revision",
        "value": stats['revision'] ?? 0,
        "color": Colors.purple,
        "detail": "Jumlah laporan yang perlu revisi adalah"
      },
      {
        "label": "Pending Ack.",
        "value": stats['pending_acknowledge'] ?? 0,
        "color": Colors.teal,
        "detail": "Jumlah laporan yang menunggu pengakuan adalah"
      },
      {
        "label": "Closed",
        "value": stats['closed'] ?? 0,
        "color": Colors.grey,
        "detail": "Jumlah laporan yang sudah ditutup adalah"
      },
      {
        "label": "Rejected",
        "value": stats['rejected'] ?? 0,
        "color": Colors.red,
        "detail": "Jumlah laporan yang ditolak adalah"
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2, // card lebih besar
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onLongPress: () {
            showModalBottomSheet(
              context: context,
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    "${item['detail']} ${item['value']}",
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                );
              },
            );
          },
          child: Card(
            color: item['color'] as Color,
            elevation: 5,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  // avatar dengan angka lebih kecil sesuai permintaan terakhir
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    radius: 22,
                    child: Text(
                      item['value'].toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12), // angka dikecilkan
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item['label'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                              blurRadius: 2,
                              color: Colors.black26,
                              offset: Offset(1, 1))
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --------------------------
  // PIE CHART (dengan persen)
  // --------------------------
  Widget _buildPieChartCard(List<String> labels, List<Color> colors, List<double> values) {
    if (values.isEmpty) return const Center(child: Text("No data available"));

    final total = values.fold(0.0, (sum, item) => sum + item);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Distribusi Status",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: List.generate(labels.length, (i) {
                    final percent = total == 0 ? 0 : (values[i] / total * 100);
                    final label = total == 0 ? '' : '${percent.toStringAsFixed(1)}%';
                    return PieChartSectionData(
                      value: values[i],
                      color: colors[i].withOpacity(0.9),
                      title: label,
                      radius: 60,
                      titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                      gradient: LinearGradient(
                        colors: [
                          colors[i].withOpacity(0.9),
                          colors[i].withOpacity(0.5)
                        ],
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
                    Container(
                      width: 12,
                      height: 12,
                      decoration:
                          BoxDecoration(color: colors[i], shape: BoxShape.circle),
                    ),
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

  // --------------------------
  // LINE CHART (tanpa desimal di sumbu Y)
  // --------------------------
  // --------------------------
// LINE CHART (tanpa desimal di sumbu Y + tidak turun ke bawah)
// --------------------------
Widget _buildLineChartCard({
  required String title,
  required List<String> labels,
  required List<List<double>> data,
  required List<Color> baseColors,
  required List<String> statusLabels,
}) {
  if (data.isEmpty) return const Center(child: Text("No data available"));

  // safety: pastikan setiap series panjangnya sama
  final maxLen = data.fold<int>(0, (prev, el) => max(prev, el.length));

  // buat spots aman untuk tiap series (jika series lebih pendek, isi 0)
  List<List<FlSpot>> allSpots = List.generate(statusLabels.length, (i) {
    List<FlSpot> spots = [];
    for (int j = 0; j < maxLen; j++) {
      final y = j < data[i].length ? data[i][j] : 0.0;
      spots.add(FlSpot(j.toDouble(), y));
    }
    return spots;
  });

  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 5,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                minY: 0, // ⬅️ Cegah garis turun ke bawah
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: Colors.grey.withOpacity(0.15),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        return Text(
                          value.toInt().toString(),
                          style: const TextStyle(fontSize: 10),
                        );
                      },
                      interval: 1,
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        int index = value.toInt();
                        if (index >= 0 && index < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              labels[index],
                              style: const TextStyle(fontSize: 10),
                            ),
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
                    preventCurveOverShooting: true, // ⬅️ agar kurva tidak loncat
                    gradient: LinearGradient(
                      colors: [
                        color.withOpacity(0.9),
                        color.withOpacity(0.5)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData:
                        BarAreaData(show: true, color: color.withOpacity(0.15)),
                    spots: allSpots[i],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // legend warna
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: List.generate(statusLabels.length, (i) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration:
                        BoxDecoration(color: baseColors[i], shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusLabels[i],
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    ),
  );
}

}
