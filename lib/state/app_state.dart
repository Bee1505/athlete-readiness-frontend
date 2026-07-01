import 'package:flutter/material.dart';

class AppState {
  static final AppState instance = AppState._internal();
  AppState._internal();

  int? userId;
  String? userEmail;
  bool isPremium = false;
  bool isAdmin = false;
  DateTime? premiumExpiresAt;
  bool notificationsEnabled = true;

  int readinessScore = 0;
  int cnsScore = 0;
  double? hrv;
  int? restingHr;
  double sleepDuration = 0;
  String readinessLabel = "Not tested";

  double hrvBaseline = 0;
  double rhrBaseline = 0;
  double cnsBaseline = 0;

  double acwr = 0;
  double acuteLoad = 0;
  double chronicLoad = 0;
  String trainingStatus = "No data";
  String riskLevel = "unknown";

  List<String> alerts = [];

  void setUserSession({
    required int id,
    required String email,
    required bool premium,
    bool admin = false,
    DateTime? expiresAt,
    bool notifications = true,
  }) {
    userId = id;
    userEmail = email;
    isPremium = premium;
    isAdmin = admin;
    premiumExpiresAt = expiresAt;
    notificationsEnabled = notifications;
  }

  void clearSession() {
    userId = null;
    userEmail = null;
    isPremium = false;
    isAdmin = false;
    premiumExpiresAt = null;
    notificationsEnabled = true;
    
    readinessScore = 0;
    cnsScore = 0;
    hrv = null;
    restingHr = null;
    sleepDuration = 0;
    readinessLabel = "Not tested";
    hrvBaseline = 0;
    rhrBaseline = 0;
    cnsBaseline = 0;
    acwr = 0;
    acuteLoad = 0;
    chronicLoad = 0;
    trainingStatus = "No data";
    riskLevel = "unknown";
    alerts.clear();
  }

  void updateReadiness({
    required int score,
    required int cns,
    double? hrvValue,
    int? rhrValue,
    required double sleep,
  }) {
    readinessScore = score;
    cnsScore = cns;
    hrv = hrvValue;
    restingHr = rhrValue;
    sleepDuration = sleep;
    readinessLabel = _labelFromScore(score);

    alerts.clear();
    if (score < 50) {
      alerts.add("Low readiness today. Prioritize recovery.");
    }
    
    if (hrvValue != null && hrvBaseline > 0) {
      double deviation = ((hrvValue - hrvBaseline) / hrvBaseline) * 100;
      if (deviation < -10) {
        alerts.add("HRV is 10%+ below baseline - consider rest day");
      }
    }

    if (rhrValue != null && rhrBaseline > 0) {
      if (rhrValue > rhrBaseline + 5) {
        alerts.add("Elevated resting heart rate - incomplete recovery");
      }
    }
  }

  void updateBaselines({
    required double hrv,
    required double rhr,
    required double cns,
  }) {
    hrvBaseline = hrv;
    rhrBaseline = rhr;
    cnsBaseline = cns;
  }

  void updateACWR({
    required double acwrValue,
    required double acute,
    required double chronic,
    required String status,
    required String risk,
  }) {
    acwr = acwrValue;
    acuteLoad = acute;
    chronicLoad = chronic;
    trainingStatus = status;
    riskLevel = risk;

    if (acwrValue > 1.5) {
      if (!alerts.contains("High injury risk - reduce training load")) {
        alerts.add("High injury risk - reduce training load");
      }
    } else {
      alerts.remove("High injury risk - reduce training load");
    }

    if (acwrValue < 0.8 && acwrValue > 0) {
      if (!alerts.contains("Detraining risk - increase training stimulus")) {
        alerts.add("Detraining risk - increase training stimulus");
      }
    } else {
      alerts.remove("Detraining risk - increase training stimulus");
    }
  }

  String _labelFromScore(int score) {
    if (score >= 85) return "Prime Performance";
    if (score >= 70) return "Ready";
    if (score >= 50) return "Caution";
    return "Recovery Required";
  }

  Color getACWRColor() {
    if (riskLevel == "low") return Colors.green;
    if (riskLevel == "moderate") return Colors.orange;
    if (riskLevel == "high") return Colors.red;
    return Colors.grey;
  }

  int get daysRemaining {
    if (premiumExpiresAt == null) return 0;
    final now = DateTime.now();
    final difference = premiumExpiresAt!.difference(now).inDays;
    return difference > 0 ? difference : 0;
  }
}