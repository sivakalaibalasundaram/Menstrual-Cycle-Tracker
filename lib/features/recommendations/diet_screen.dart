import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../core/models/user_health_data.dart';
import '../../core/services/gemini_service.dart';

class DietScreen extends StatefulWidget {
  final String phase;
  final UserHealthData user;

  const DietScreen({super.key, required this.phase, required this.user});

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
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
    
    String result = await gemini.generateDietPlan(widget.phase, conditions, widget.user.bmi);
    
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
      appBar: AppBar(title: Text("Diet for ${widget.phase}")),
      body: _isLoading 
        ? const Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text("Analyzing cycles & nutrients..."),
            ],
          ))
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Markdown(data: _plan ?? "Failed to load."),
          ),
    );
  }
}
