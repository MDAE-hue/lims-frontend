import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class Report {
  final int id;
  final dynamic status;
  final DateTime createdAt;

  Report({required this.id, required this.status, required this.createdAt});
}

class Stats {
  int requested;
  int inProgress;
  int pendingReview;
  int closed;

  Stats({this.requested = 0, this.inProgress = 0, this.pendingReview = 0, this.closed = 0});
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool loading = true;
  Stats stats = Stats();
  Map<String, List<int>> reportData = {
    "requested": [0, 0, 0, 0, 0, 0],
    "inProgress": [0, 0, 0, 0, 0, 0],
    "pendingReview": [0, 0, 0, 0, 0, 0],
    "closed": [0, 0, 0, 0, 0, 0],
  };

  final List<String> labels = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"];

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    setState(() => loading = true);

    // Dummy data
    final dummyReports = [
      Report(id: 1, status: "Requested", createdAt: DateTime.parse("2025-01-10")),
      Report(id: 2, status: "In Progress", createdAt: DateTime.parse("2025-02-12")),
      Report(id: 3, status: "Pending Review", createdAt: DateTime.parse("2025-03-14")),
      Report(id: 4, status: "Closed", createdAt: DateTime.parse("2025-04-16")),
    ];

    Stats newStats = Stats();
    List<int> monthlyRequested = [0, 0, 0, 0, 0, 0];
    List<int> monthlyInProgress = [0, 0, 0, 0, 0, 0];
    List<int> monthlyPendingReview = [0, 0, 0, 0, 0, 0];
    List<int> monthlyClosed = [0, 0, 0, 0, 0, 0];

    for (var r in dummyReports) {
      String statusText = r.status is String ? r.status : r.status['name'] ?? "";

      switch (statusText.toLowerCase()) {
        case "requested":
          newStats.requested++;
          break;
        case "in progress":
          newStats.inProgress++;
          break;
        case "pending review":
          newStats.pendingReview++;
          break;
        case "closed":
          newStats.closed++;
          break;
      }

      int month = r.createdAt.month - 1;
      if (month >= 0 && month < 6) {
        if (statusText.toLowerCase() == "requested") monthlyRequested[month]++;
        if (statusText.toLowerCase() == "in progress") monthlyInProgress[month]++;
        if (statusText.toLowerCase() == "pending review") monthlyPendingReview[month]++;
        if (statusText.toLowerCase() == "closed") monthlyClosed[month]++;
      }
    }

    setState(() {
      stats = newStats;
      reportData = {
        "requested": monthlyRequested,
        "inProgress": monthlyInProgress,
        "pendingReview": monthlyPendingReview,
        "closed": monthlyClosed,
      };
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Map<String, double> pieData = {
      "Requested": stats.requested.toDouble(),
      "In Progress": stats.inProgress.toDouble(),
      "Pending Review": stats.pendingReview.toDouble(),
      "Closed": stats.closed.toDouble(),
    };

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCard("Requested", stats.requested, Colors.pink),
                        _buildCard("In Progress", stats.inProgress, Colors.orange),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCard("Pending Review", stats.pendingReview, Colors.green),
                        _buildCard("Closed", stats.closed, Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Bar Chart Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text("Monthly Reports Overview", style: TextStyle(fontSize: 18)),
                            const SizedBox(height: 10),
                            SizedBox(height: 250, child: _buildBarChart()),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Pie Chart Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text("Reports Distribution", style: TextStyle(fontSize: 18)),
                            const SizedBox(height: 10),
                            SizedBox(height: 250, child: _buildPieChart(pieData)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCard(String label, int value, Color color) {
    return Card(
      color: color,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("$value", style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<String, double> data) {
    final sections = data.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        title: "${e.key}\n${e.value.toInt()}",
        color: _getColorForLabel(e.key),
        radius: 60,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return PieChart(PieChartData(
      sections: sections,
      sectionsSpace: 2,
      centerSpaceRadius: 40,
      borderData: FlBorderData(show: false),
    ));
  }

  Widget _buildBarChart() {
    List<BarChartGroupData> barGroups = [];
    for (int i = 0; i < labels.length; i++) {
      barGroups.add(
        BarChartGroupData(x: i, barRods: [
          BarChartRodData(toY: reportData["requested"]![i].toDouble(), color: Colors.pink),
          BarChartRodData(toY: reportData["inProgress"]![i].toDouble(), color: Colors.orange),
          BarChartRodData(toY: reportData["pendingReview"]![i].toDouble(), color: Colors.green),
          BarChartRodData(toY: reportData["closed"]![i].toDouble(), color: Colors.blue),
        ], showingTooltipIndicators: [0, 1, 2, 3]),
      );
    }

    return BarChart(
      BarChartData(
        maxY: _getMaxY(),
        barGroups: barGroups,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, _) {
                int index = value.toInt();
                if (index >= 0 && index < labels.length) {
                  return Text(labels[index]);
                }
                return const Text('');
              },
            ),
          ),
        ),
        gridData: FlGridData(show: true),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: true),
      ),
    );
  }

  double _getMaxY() {
    double maxY = 0;
    for (var list in reportData.values) {
      for (var val in list) {
        if (val > maxY) maxY = val.toDouble();
      }
    }
    return maxY + 2;
  }

  Color _getColorForLabel(String label) {
    switch (label) {
      case "Requested":
        return Colors.pink;
      case "In Progress":
        return Colors.orange;
      case "Pending Review":
        return Colors.green;
      case "Closed":
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
