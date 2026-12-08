import 'package:flutter/foundation.dart';
import '../models/user_health_data.dart';
import 'storage_service.dart';

class AuthService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  UserHealthData? _currentUser;
  bool _isLoading = true;

  UserHealthData? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  bool get isLoggedIn => _currentUser != null;

  AuthService() {
    _init();
  }

  Future<void> _init() async {
    // Check if remember me is active
    bool remember = await _storageService.getRememberMe();
    if (remember) {
       // If remember is true, we still need to load data to be "logged in"
       // We can bypass PIN check
       await _loadUser();
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadUser() async {
    _currentUser = await _storageService.getUserData();
    notifyListeners();
  }

  Future<bool> register(UserHealthData data, String pin) async {
    try {
      await _storageService.saveUserData(data);
      await _storageService.savePin(pin);
      _currentUser = data;
      // Registrations don't default to remember me unless we add a checkbox there, 
      // but usually registration -> auto login implies session active.
      // We'll leave remember as false by default on register until explicit login or we can default true.
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Registration error: $e");
      return false;
    }
  }

  Future<bool> login(String pin, {bool rememberMe = false}) async {
    if (await _storageService.verifyPin(pin)) {
      await _storageService.setRememberMe(rememberMe);
      await _loadUser();
      return true;
    }
    return false;
  }
  
  Future<void> logout() async {
    await _storageService.setRememberMe(false);
    _currentUser = null;
    notifyListeners();
  }
  
  // Update data without changing pin
  Future<void> updateUserHealth(UserHealthData newData) async {
    await _storageService.saveUserData(newData);
    _currentUser = newData;
    notifyListeners();
  }

  Future<bool> hasUser() => _storageService.hasUser();
}
