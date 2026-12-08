import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static const String _apiKeyKey = 'gemini_api_key';
  
  // List of models to try in order of preference
  final List<String> _models = [
    'gemini-2.5-flash',
    'gemini-2.5-flash-lite',
    'gemini-2.0-flash',
    'gemini-2.0-flash-001',
    'gemini-2.0-flash-lite-001',
    'gemini-2.0-flash-lite',
    'gemini-2.0-flash-lite-preview-02-05',
    'gemini-2.0-flash-lite-preview',
    'gemini-exp-1206',
    'gemini-flash-latest',
    'gemini-flash-lite-latest',
    'gemini-pro-latest',
    'gemini-2.5-pro',
    'gemini-2.5-flash-preview-09-2025',
    'gemini-2.5-flash-lite-preview-09-2025',
    'gemini-3-pro-preview',
    'gemini-3-flash-preview',
  ];

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyKey, apiKey);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiKeyKey);
  }

  Future<String> generateDietPlan(String phase, String conditions, double bmi) async {
    final prompt = "Generate a personalized diet plan for a woman in her $phase. "
        "She has these conditions: $conditions. Her BMI is ${bmi.toStringAsFixed(1)}. "
        "Include breakfast, lunch, dinner, and snacks. Suggest specific nutrients to focus on.";
    return await _generateWithFallback(prompt);
  }

  Future<String> generateExercisePlan(String phase, String conditions) async {
    final prompt = "Suggest suitable exercises for a woman in her $phase. "
        "Conditions: $conditions. "
        "Focus on safety and symptom relief. Provide a brief routine.";
    return await _generateWithFallback(prompt);
  }

  Future<String> _generateWithFallback(String prompt) async {
    const apiKey = "AIzaSyC-h629TX5CSl5ma7K9fbiQJSJ00P-3vv0";
    
    for (final modelName in _models) {
      try {
        final model = GenerativeModel(
          model: modelName,
          apiKey: apiKey,
        );

        final content = [Content.text(prompt)];
        final response = await model.generateContent(content);
        
        if (response.text != null && response.text!.isNotEmpty) {
          debugPrint("Success with model: $modelName");
          return response.text!;
        }
      } catch (e) {
        debugPrint("Failed with model: $modelName. Error: $e");
        continue; // Try next model
      }
    }

    return "Error: Unable to generate content. specific quota limits may have been reached for all available models.";

  }

  // Chat Support
  Future<String> continueChat(List<Content> history, String message) async {
    const apiKey = "AIzaSyC-h629TX5CSl5ma7K9fbiQJSJ00P-3vv0";
    
    // Construct the full content for this turn
    // Ideally we use startChat() but to support our robust fallback loop (switching models mid-stream),
    // we might need to use generateContent with the full history + new message.
    // However, google_generative_ai 'Content' objects are what we need.
    
    List<Content> fullRequest = List.from(history);
    fullRequest.add(Content.text(message));

    for (final modelName in _models) {
      try {
        final model = GenerativeModel(
          model: modelName,
          apiKey: apiKey,
        );

        final response = await model.generateContent(fullRequest);
        
        if (response.text != null && response.text!.isNotEmpty) {
          debugPrint("Chat Success with model: $modelName");
          return response.text!;
        }
      } catch (e) {
        debugPrint("Chat Failed with model: $modelName. Error: $e");
        continue;
      }
    }

    return "Error: Unable to reply. Please try again.";
  }
}
