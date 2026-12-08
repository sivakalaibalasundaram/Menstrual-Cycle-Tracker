import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_health_data.dart';

class StorageService {
  static const String _userKey = 'user_health_data';
  static const String _pinKey = 'user_pin';

  Future<void> saveUserData(UserHealthData data) async {
    final prefs = await SharedPreferences.getInstance();
    String jsonString = jsonEncode(data.toJson());
    await prefs.setString(_userKey, jsonString);
  }

  Future<UserHealthData?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(_userKey);
    if (jsonString == null) return null;
    return UserHealthData.fromJson(jsonDecode(jsonString));
  }
  
  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    String? storedPin = prefs.getString(_pinKey);
    return storedPin == pin;
  }

  Future<bool> hasUser() async {
     final prefs = await SharedPreferences.getInstance();
     return prefs.containsKey(_userKey);
  }
  
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_remembered', value);
  }

  Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_remembered') ?? false;
  }
}
