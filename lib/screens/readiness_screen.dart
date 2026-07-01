import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_shell.dart';

class ReadinessScreen extends StatefulWidget {
  const ReadinessScreen({super.key});

  @override
  State<ReadinessScreen> createState() => _ReadinessScreenState();
}

class _ReadinessScreenState extends State<ReadinessScreen> {
  // OBJECTIVE METRICS
  final TextEditingController _hrvController = TextEditingController();
  final TextEditingController _rhrController = TextEditingController();
  double sleepDuration = 7.0;

  // SUBJECTIVE METRICS (1-10 scale)
  double sleepQuality = 5;
  double soreness = 5;
  double stress = 5;
  double mood = 5;

  // CNS TAP TEST
  int tapCount = 0;
  int timeLeft = 10;
  bool isTesting = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _hrvController.dispose();
    _rhrController.dispose();
    super.dispose();
  }

  // ================= CNS LOGIC =================
  void startTapTest() {
    setState(() {
      tapCount = 0;
      timeLeft = 10;
      isTesting = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => timeLeft--);
      if (timeLeft == 0) {
        timer.cancel();
        setState(() => isTesting = false);
      }
    });
  }

  void registerTap() {
    if (isTesting) {
      setState(() => tapCount++);
    }
  }

  // ================= SUBMIT =================
  Future<void> submitReadiness() async {
    if (tapCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete the CNS tap test first")),
      );
      return;
    }

    final data = {
      "sleep_duration": sleepDuration,
      "sleep_quality": sleepQuality.round(),
      "soreness": soreness.round(),
      "stress": stress.round(),
      "mood": mood.round(),
      "cns_score": tapCount,
    };

    // Add optional objective metrics if provided
    if (_hrvController.text.isNotEmpty) {
      data["hrv"] = double.parse(_hrvController.text);
    }
    if (_rhrController.text.isNotEmpty) {
      data["resting_hr"] = int.parse(_rhrController.text);
    }

    final error = await ApiService.saveReadiness(data);

    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Readiness synced successfully!"),
          backgroundColor: Colors.green,
        ),
      );
      
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        // If we can't pop (e.g., accessed via bottom nav), go to HomeShell
         Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeShell()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $error"), backgroundColor: Colors.red),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Daily Check-In", style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== OBJECTIVE METRICS =====
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "OBJECTIVE METRICS",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          icon: Icon(Icons.help_outline, color: Colors.white54, size: 20),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                backgroundColor: Color(0xFF222222),
                                title: Text("About Metrics", style: TextStyle(color: Colors.white)),
                                content: Text(
                                  "Heart Rate Variability (HRV) and Resting Heart Rate (RHR) are best measured using a smartwatch (Apple Watch, Garmin, Oura, etc.) or a dedicated app.\n\nIf you don't have a device, you can leave these fields blank. The app will calculate your readiness based on your sleep, wellness, and tap test.",
                                  style: TextStyle(color: Colors.white70),
                                ),
                                actions: [
                                  TextButton(
                                    child: Text("GOT IT", style: TextStyle(color: Colors.limeAccent)),
                                    onPressed: () => Navigator.pop(context),
                                  )
                                ],
                              ),
                            );
                          },
                        )
                      ],
                    ),
                    const SizedBox(height: 16),

                    // HRV Input (Optional)
                    TextField(
                      controller: _hrvController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "HRV (ms) - Optional",
                        labelStyle: const TextStyle(color: Colors.white70),
                        hintText: "e.g., 65",
                        hintStyle: const TextStyle(color: Colors.white38),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.limeAccent),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // RHR Input (Optional)
                    TextField(
                      controller: _rhrController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Resting HR (bpm) - Optional",
                        labelStyle: const TextStyle(color: Colors.white70),
                        hintText: "e.g., 54",
                        hintStyle: const TextStyle(color: Colors.white38),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.limeAccent),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Sleep Duration
                    Text(
                      "Sleep Duration: ${sleepDuration.toStringAsFixed(1)} hours",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Slider(
                      value: sleepDuration,
                      min: 4,
                      max: 12,
                      divisions: 16,
                      activeColor: Colors.limeAccent,
                      label: "${sleepDuration.toStringAsFixed(1)}h",
                      onChanged: (v) => setState(() => sleepDuration = v),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== SUBJECTIVE METRICS =====
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.psychology, color: Colors.blueAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "WELLNESS QUESTIONNAIRE",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _slider("Sleep Quality", sleepQuality,
                        (v) => setState(() => sleepQuality = v)),
                    _slider("Muscle Soreness", soreness,
                        (v) => setState(() => soreness = v)),
                    _slider("Stress Level", stress,
                        (v) => setState(() => stress = v)),
                    _slider(
                        "Mood", mood, (v) => setState(() => mood = v)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== CNS TAP TEST =====
              _card(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.bolt, color: Colors.yellowAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "CNS TAP SPEED TEST",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: isTesting ? registerTap : startTapTest,
                      child: Container(
                        height: 160,
                        width: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.limeAccent,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.limeAccent.withOpacity(0.6),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            isTesting ? "$timeLeft" : "TAP TO START",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Text(
                      isTesting
                          ? "Tap as fast as you can!"
                          : tapCount == 0
                              ? "Complete the test to continue"
                              : "Taps recorded: $tapCount",
                      style: TextStyle(
                        color: tapCount == 0 ? Colors.redAccent : Colors.white70,
                        fontWeight: tapCount == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ===== SUBMIT BUTTON =====
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isTesting ? null : submitReadiness,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.limeAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "CALCULATE READINESS",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _slider(String label, double value, ValueChanged<double> onChanged) {
    // Determine the range label based on value
    String getRangeLabel(double val) {
      int rounded = val.round();
      if (rounded >= 1 && rounded <= 3) return "Low";
      if (rounded >= 4 && rounded <= 6) return "Medium";
      if (rounded >= 7 && rounded <= 10) return "High";
      return "";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text(
              "${value.round()} - ${getRangeLabel(value)}",
              style: const TextStyle(
                color: Colors.limeAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            valueIndicatorColor: Colors.limeAccent,
            valueIndicatorTextStyle: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
            showValueIndicator: ShowValueIndicator.onDrag,
          ),
          child: Slider(
            value: value,
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: Colors.limeAccent,
            label: value.round().toString(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}