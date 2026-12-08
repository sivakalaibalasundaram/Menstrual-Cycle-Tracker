import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../core/models/user_health_data.dart';
import '../../core/services/gemini_service.dart';

class ExerciseScreen extends StatefulWidget {
  final String phase;
  final UserHealthData user;

  const ExerciseScreen({super.key, required this.phase, required this.user});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  String? _plan;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _generatePlan();
  }

  void _generatePlan() async {
    final gemini = GeminiService();
    String conditions = widget.user.conditions.join(", ");
    if (conditions.isEmpty) conditions = "None";
    
    String result = await gemini.generateExercisePlan(widget.phase, conditions);
    
    if (mounted) {
      setState(() {
        _plan = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Exercises for ${widget.phase}")),
      body: _isLoading 
        ? const Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text("Finding best workouts..."),
            ],
          ))
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Markdown(data: _plan ?? "Failed to load."),
          ),
    );
  }
}
