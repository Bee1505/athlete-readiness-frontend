import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../services/pdf_service.dart';
import '../state/app_state.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<dynamic> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final readinessData = await ApiService.getReadinessHistory(limit: 7);
    final trainingData = await ApiService.getTrainingHistory(days: 7);

    if (readinessData != null && trainingData != null) {
      // Logic to sum training_load by day for the Bar Chart
      Map<String, double> dailyLoadMap = {};
      for (var session in trainingData) {
        // Extract just the date 'YYYY-MM-DD' from the ISO string
        String dateKey = session['date'].split('T')[0];
        dailyLoadMap[dateKey] =
            (dailyLoadMap[dateKey] ?? 0) +
            (session['training_load'] ?? 0).toDouble();
      }

      setState(() {
        history = readinessData.reversed.toList();
        // We now have a clean map of daily totals for the Load chart!
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return Scaffold(
      backgroundColor: state.isPremium ? const Color(0xFF0A0E21) : Colors.black,
      appBar: AppBar(
        backgroundColor: state.isPremium ? const Color(0xFF0A0E21) : Colors.black,
        elevation: 0,
        title: const Text(
          "PERFORMANCE TRENDS",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _chartCard(
                    title: "CNS Recovery",
                    subtitle: "Tap Test Consistency",
                    chart: _cnsLineChart(),
                  ),
                  const SizedBox(height: 20),
                  _chartCard(
                    title: "Readiness vs. Load",
                    subtitle: "Score Correlation",
                    chart: _combinedBarChart(),
                  ),
                  const SizedBox(height: 20),
                  if (state.isPremium) ...[
                    _chartCard(
                      title: "Monthly Readiness Heatmap",
                      subtitle: "30-Day Consistency",
                      chart: _readinessHeatmap(),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () async {
                          await PdfService.generateCoachReport(history);
                        },
                        icon: const Icon(Icons.picture_as_pdf, color: Colors.black),
                        label: const Text(
                          "EXPORT COACH'S REPORT (PDF)",
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
    );
  }

  // ===== CHART CARD STYLING =====
  Widget _chartCard({
    required String title,
    required String subtitle,
    required Widget chart,
  }) {
    final state = AppState.instance;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: state.isPremium ? const Color(0xFF1A1F38) : const Color(0xFF111111),
        borderRadius: BorderRadius.circular(24),
        border: state.isPremium 
          ? Border.all(color: const Color(0xFFFFD700).withOpacity(0.1), width: 1)
          : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 30),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  // ===== CNS LINE CHART (SMOOTH GRADIENT) =====
  Widget _cnsLineChart() {
    final state = AppState.instance;
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.white10, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(show: false), // Clean look like the image
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: history
                .asMap()
                .entries
                .map(
                  (e) => FlSpot(
                    e.key.toDouble(),
                    (e.value['cns_score'] ?? 0).toDouble(),
                  ),
                )
                .toList(),
            isCurved: true,
            color: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  (state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent).withOpacity(0.3),
                  Colors.transparent,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== READINESS HEATMAP (SIMULATED FOR NOW) =====
  Widget _readinessHeatmap() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: 30,
      itemBuilder: (context, index) {
        // Dummy logic to color the grid based on index (simulating readiness)
        Color cellColor;
        if (index % 5 == 0) {
          cellColor = Colors.red.withOpacity(0.6);
        } else if (index % 3 == 0) cellColor = Colors.orange.withOpacity(0.6);
        else cellColor = Colors.green.withOpacity(0.6);

        return Container(
          decoration: BoxDecoration(
            color: cellColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              (index + 1).toString(),
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
        );
      },
    );
  }

  // ===== BAR CHART (READINESS SCORES) =====
  Widget _combinedBarChart() {
    final state = AppState.instance;
    return BarChart(
      BarChartData(
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(show: false),
        gridData: FlGridData(show: false),
        barGroups: history.asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: (e.value['readiness_score'] ?? 0).toDouble(),
                color: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
                width: 16,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
