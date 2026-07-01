import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';

class TrainingLogScreen extends StatefulWidget {
  const TrainingLogScreen({super.key});

  @override
  State<TrainingLogScreen> createState() => _TrainingLogScreenState();
}

class _TrainingLogScreenState extends State<TrainingLogScreen> {
  List<Exercise> exercises = [];
  int selectedType = 0;

  final List<_WorkoutType> workoutTypes = const [
    _WorkoutType("Weightlifting", Icons.fitness_center),
    _WorkoutType("Cardio", Icons.directions_run),
    _WorkoutType("Sport", Icons.sports_basketball),
    _WorkoutType("HIIT", Icons.flash_on),
  ];

  double duration = 45;
  double rpe = 5;

  int get sessionLoad => (duration * rpe).round();

  @override
  void initState() {
    super.initState();
    _loadACWR();
  }

  Future<void> _loadACWR() async {
    final data = await ApiService.getACWR();
    if (data != null && mounted) {
      setState(() {
        AppState.instance.updateACWR(
          acwrValue: (data["acwr"] ?? 0).toDouble(),
          acute: (data["acute_load"] ?? 0).toDouble(),
          chronic: (data["chronic_load"] ?? 0).toDouble(),
          status: data["status"] ?? "No data",
          risk: data["risk_level"] ?? "unknown",
        );
      });
    }
  }

  void _addExerciseDialog() {
    final nameCtrl = TextEditingController();
    final setsCtrl = TextEditingController();
    final repsCtrl = TextEditingController();
    final weightCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: const Text(
          "Add Exercise",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field("Name (e.g. Squat)", nameCtrl, isText: true),
            _field("Sets", setsCtrl),
            _field("Reps", repsCtrl),
            _field("Weight (kg)", weightCtrl),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                exercises.add(
                  Exercise(
                    nameCtrl.text,
                    int.tryParse(setsCtrl.text) ?? 0,
                    int.tryParse(repsCtrl.text) ?? 0,
                    int.tryParse(weightCtrl.text) ?? 0,
                  ),
                );
              });
              Navigator.pop(context);
            },
            child: const Text(
              "ADD",
              style: TextStyle(color: Colors.limeAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {bool isText = false}) {
    return TextField(
      controller: c,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.white24),
        ),
      ),
      keyboardType: isText ? TextInputType.text : TextInputType.number,
    );
  }

  Widget _statusBadge(String status) {
    bool isAlert = status == "High Risk" || status == "Overreaching";
    bool isOptimal = status == "Optimal";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAlert
            ? Colors.red.withOpacity(0.1)
            : isOptimal
                ? Colors.green.withOpacity(0.1)
                : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAlert
              ? Colors.red
              : isOptimal
                  ? Colors.green
                  : Colors.orange,
          width: 1,
        ),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isAlert
              ? Colors.red
              : isOptimal
                  ? Colors.green
                  : Colors.orange,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "TRAINING LOG",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadACWR,
        color: Colors.limeAccent,
        backgroundColor: Colors.black,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "ACUTE TRAINING LOAD (7-DAY AVG)",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.acuteLoad == 0
                            ? "--"
                            : state.acuteLoad.toStringAsFixed(0),
                        style: const TextStyle(
                          color: Colors.limeAccent,
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _statusBadge(state.trainingStatus),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.acwr > 0)
                    Text(
                      "ACWR: ${state.acwr.toStringAsFixed(2)} • Chronic: ${state.chronicLoad.toStringAsFixed(0)}",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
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
                    "WORKOUT TYPE",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(workoutTypes.length, (index) {
                      final type = workoutTypes[index];
                      final isSelected = index == selectedType;
                      return GestureDetector(
                        onTap: () => setState(() => selectedType = index),
                        child: Column(
                          children: [
                            Container(
                              height: 60,
                              width: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.limeAccent
                                      : Colors.white12,
                                  width: 2,
                                ),
                                color: isSelected
                                    ? Colors.limeAccent.withOpacity(0.05)
                                    : Colors.transparent,
                              ),
                              child: Icon(
                                type.icon,
                                color: isSelected
                                    ? Colors.limeAccent
                                    : Colors.white38,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              type.label,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white38,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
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
                    "SESSION INTENSITY",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "RPE (1-10)",
                        style: TextStyle(color: Colors.white),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "${rpe.round()}",
                            style: const TextStyle(
                              color: Colors.limeAccent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _getRPELabel(rpe),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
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
                      value: rpe,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      activeColor: Colors.limeAccent,
                      label: rpe.round().toString(),
                      onChanged: (v) => setState(() => rpe = v),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Duration (min)",
                        style: TextStyle(color: Colors.white),
                      ),
                      Text(
                        "${duration.round()}",
                        style: const TextStyle(
                          color: Colors.limeAccent,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: duration,
                    min: 10,
                    max: 180,
                    divisions: 17,
                    activeColor: Colors.limeAccent,
                    onChanged: (v) => setState(() => duration = v),
                  ),

                  const SizedBox(height: 15),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getTrainingRecommendation(state),
                      style: TextStyle(
                        color: _getRecommendationColor(state),
                        fontSize: 12,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "EXERCISES",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        "Session Load: $sessionLoad",
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (exercises.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        "No exercises added yet",
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ),
                  ...exercises.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        "• ${e.name}: ${e.sets}x${e.reps} @ ${e.weight}kg",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addExerciseDialog,
                    icon: const Icon(
                      Icons.add,
                      color: Colors.limeAccent,
                      size: 18,
                    ),
                    label: const Text(
                      "ADD EXERCISE",
                      style: TextStyle(color: Colors.limeAccent, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.limeAccent,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () async {
                final load = sessionLoad;
                
                try {
                  final response = await ApiService.saveTraining({
                    "workout_type": workoutTypes[selectedType].label,
                    "duration": duration.round(),
                    "rpe": rpe.round(),
                    "training_load": load,
                  });

                  if (response != null && response['acwr_data'] != null) {
                    final acwrData = response['acwr_data'];
                    state.updateACWR(
                      acwrValue: (acwrData["acwr"] ?? 0).toDouble(),
                      acute: (acwrData["acute_load"] ?? 0).toDouble(),
                      chronic: (acwrData["chronic_load"] ?? 0).toDouble(),
                      status: acwrData["status"] ?? "No data",
                      risk: acwrData["risk_level"] ?? "unknown",
                    );
                  }

                  setState(() {
                    exercises.clear();
                    duration = 45;
                    rpe = 5;
                  });

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Workout synchronized successfully"),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Error: $e"),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text(
                "SAVE WORKOUT",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
  }

  String _getRPELabel(double rpe) {
    int rounded = rpe.round();
    if (rounded >= 1 && rounded <= 3) return "Low (Easy)";
    if (rounded >= 4 && rounded <= 6) return "Medium";
    if (rounded >= 7 && rounded <= 10) return "High (Max Effort)";
    return "";
  }

  String _getTrainingRecommendation(AppState state) {
    if (state.riskLevel == "high") {
      return "⚠️ HIGH INJURY RISK: Your ACWR is ${state.acwr.toStringAsFixed(2)}. Reduce load significantly today.";
    }

    if (state.readinessScore >= 85) {
      return "✓ PRIME: Readiness ${state.readinessScore}. You can handle high intensity training today.";
    } else if (state.readinessScore >= 70) {
      return "✓ READY: Readiness ${state.readinessScore}. Moderate to high intensity is appropriate.";
    } else if (state.readinessScore >= 50) {
      return "⚠ CAUTION: Readiness ${state.readinessScore}. Keep intensity moderate today.";
    } else if (state.readinessScore > 0) {
      return "🛑 RECOVERY: Readiness ${state.readinessScore}. Consider a rest day or active recovery only.";
    } else {
      return "Complete your daily readiness test for recommendations.";
    }
  }

  Color _getRecommendationColor(AppState state) {
    if (state.riskLevel == "high") return Colors.red;
    if (state.readinessScore >= 70) return Colors.limeAccent;
    if (state.readinessScore >= 50) return Colors.orange;
    if (state.readinessScore > 0) return Colors.red;
    return Colors.white70;
  }
}

class _WorkoutType {
  final String label;
  final IconData icon;
  const _WorkoutType(this.label, this.icon);
}

class Exercise {
  final String name;
  final int sets;
  final int reps;
  final int weight;
  Exercise(this.name, this.sets, this.reps, this.weight);
}