import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/recommendation_service.dart';
import '../state/app_state.dart';
import 'readiness_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      final results = await Future.wait([
        ApiService.getLatestReadiness(),
        ApiService.getBaselines(),
        ApiService.getACWR(),
      ]);

      final readinessData = results[0];
      final baselineData = results[1];
      final acwrData = results[2];

      if (readinessData != null) {
        AppState.instance.updateReadiness(
          score: (readinessData["readiness_score"] ?? 0).toInt(),
          cns: (readinessData["cns_score"] ?? 0).toInt(),
          hrvValue: readinessData["hrv"]?.toDouble(),
          rhrValue: readinessData["resting_hr"]?.toInt(),
          sleep: (readinessData["sleep_duration"] ?? 0).toDouble(),
        );
      }

      if (baselineData != null) {
        AppState.instance.updateBaselines(
          hrv: (baselineData["hrv_baseline"] ?? 0).toDouble(),
          rhr: (baselineData["rhr_baseline"] ?? 0).toDouble(),
          cns: (baselineData["cns_baseline"] ?? 0).toDouble(),
        );
      }

      if (acwrData != null) {
        AppState.instance.updateACWR(
          acwrValue: (acwrData["acwr"] ?? 0).toDouble(),
          acute: (acwrData["acute_load"] ?? 0).toDouble(),
          chronic: (acwrData["chronic_load"] ?? 0).toDouble(),
          status: acwrData["status"] ?? "No data",
          risk: acwrData["risk_level"] ?? "unknown",
        );
      }

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Error loading dashboard data: $e");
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
        title: Row(
          children: const [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person, color: Colors.white, size: 18),
            ),
            SizedBox(width: 12),
            Text("Dashboard", style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAllData,
        color: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
        backgroundColor: state.isPremium ? const Color(0xFF0A0E21) : Colors.black,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (state.isPremium && state.acwr > 1.5)
                const _InjuryRiskAlert(),
              
              const SizedBox(height: 12),

              _card(
                child: Column(
                  children: [
                    const Text(
                      "READINESS SCORE",
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          height: 180,
                          width: 180,
                          child: CircularProgressIndicator(
                            value: state.readinessScore / 100,
                            strokeWidth: 12,
                            backgroundColor: Colors.white12,
                            valueColor: AlwaysStoppedAnimation(
                              state.isPremium && state.readinessScore >= 70 
                                ? const Color(0xFFFFD700) 
                                : _getReadinessColor(state.readinessScore),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              state.readinessScore == 0
                                  ? "--"
                                  : state.readinessScore.toString(),
                              style: TextStyle(
                                color: (state.isPremium && state.readinessScore >= 70)
                                    ? const Color(0xFFFFD700)
                                    : _getReadinessColor(state.readinessScore),
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              state.readinessLabel,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (state.isPremium)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                                SizedBox(width: 8),
                                Text(
                                  "PREMIUM INSIGHT",
                                  style: TextStyle(
                                    color: Color(0xFFFFD700),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              RecommendationService.getCombinedRecommendation(
                                state.readinessScore.toDouble(),
                                state.acwr,
                              ),
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.lock_outline, color: Colors.white54, size: 16),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Upgrade to Premium for personalized insights",
                                style: TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReadinessScreen(),
                          ),
                        );
                        await _loadAllData();
                      },
                      child: Text(
                        "START DAILY CHECK-IN",
                        style: TextStyle(
                          color: state.isPremium ? Colors.black : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "PHYSIOLOGICAL MARKERS",
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _metricRow(
                      "HRV",
                      state.hrv != null
                          ? "${state.hrv!.toStringAsFixed(1)} ms"
                          : "Not recorded",
                      state.hrvBaseline > 0
                          ? "Baseline: ${state.hrvBaseline.toStringAsFixed(1)} ms"
                          : null,
                      prescription: state.isPremium && state.hrv != null
                          ? RecommendationService.getHRVPrescription(state.hrv!, state.hrvBaseline)
                          : null,
                    ),

                    const Divider(color: Colors.white12, height: 24),

                    _metricRow(
                      "Resting HR",
                      state.restingHr != null
                          ? "${state.restingHr} bpm"
                          : "Not recorded",
                      state.rhrBaseline > 0
                          ? "Baseline: ${state.rhrBaseline.toStringAsFixed(0)} bpm"
                          : null,
                    ),

                    const Divider(color: Colors.white12, height: 24),

                    _metricRow(
                      "Sleep",
                      "${state.sleepDuration.toStringAsFixed(1)} hours",
                      null,
                    ),

                    const Divider(color: Colors.white12, height: 24),

                    _metricRow(
                      "CNS",
                      "${state.cnsScore} taps",
                      state.cnsBaseline > 0
                          ? "Baseline: ${state.cnsBaseline.toStringAsFixed(0)} taps"
                          : null,
                      prescription: state.isPremium && state.cnsScore > 0
                          ? RecommendationService.getCNSPrescription(state.cnsScore, state.cnsBaseline)
                          : null,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TRAINING LOAD MANAGEMENT",
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "ACWR",
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          state.acwr == 0 ? "--" : state.acwr.toStringAsFixed(2),
                          style: TextStyle(
                            color: state.getACWRColor(),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Status:", style: TextStyle(color: Colors.white70)),
                        Text(
                          state.trainingStatus,
                          style: TextStyle(
                            color: state.getACWRColor(),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Acute Load",
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            Text(
                              state.acuteLoad == 0
                                  ? "--"
                                  : state.acuteLoad.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              "Chronic Load",
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            Text(
                              state.chronicLoad == 0
                                  ? "--"
                                  : state.chronicLoad.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getACWRGuidance(state.acwr),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          if (state.isPremium && state.acwr > 0) ...[
                            const Divider(color: Colors.white12, height: 16),
                            Text(
                              RecommendationService.getACWRRecommendation(state.acwr),
                              style: TextStyle(
                                color: state.isPremium ? const Color(0xFFFFD700) : Colors.limeAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (state.alerts.isNotEmpty)
                Column(
                  children: state.alerts.map((alert) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade700,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              alert,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    final state = AppState.instance;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: state.isPremium ? const Color(0xFF1A1F38) : const Color(0xFF111111),
        borderRadius: BorderRadius.circular(24),
        border: state.isPremium 
          ? Border.all(color: const Color(0xFFFFD700).withOpacity(0.1), width: 1)
          : null,
        boxShadow: state.isPremium 
          ? [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
          : null,
      ),
      child: child,
    );
  }

  Widget _metricRow(String label, String value, String? baseline, {String? prescription}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (baseline != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              baseline,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
        if (prescription != null)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              prescription,
              style: const TextStyle(color: Color(0xFFFFD700), fontSize: 11, fontStyle: FontStyle.italic),
            ),
          ),
      ],
    );
  }

  Color _getReadinessColor(int score) {
    if (score >= 85) return Colors.green;
    if (score >= 70) return Colors.limeAccent;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  String _getACWRGuidance(double acwr) {
    if (acwr == 0) return "Complete training sessions to see your load ratio";
    if (acwr < 0.8) return "Training load is low - consider increasing volume";
    if (acwr <= 1.3) return "Optimal training load - good balance of stress and recovery";
    if (acwr <= 1.5) return "Training load is increasing - monitor closely";
    return "High injury risk - reduce training volume and prioritize recovery";
  }
}

class _InjuryRiskAlert extends StatefulWidget {
  const _InjuryRiskAlert();

  @override
  State<_InjuryRiskAlert> createState() => _InjuryRiskAlertState();
}

class _InjuryRiskAlertState extends State<_InjuryRiskAlert> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.1, end: 0.3).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.red.withOpacity(_animation.value * 3), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(_animation.value),
                blurRadius: 15,
                spreadRadius: 2,
              )
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "HIGH INJURY RISK DETECTED",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Your acute load is significantly higher than chronic. Reduce intensity immediately.",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}