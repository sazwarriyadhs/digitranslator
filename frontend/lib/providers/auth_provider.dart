import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = true; // DEVELOPMENT: Always authenticated
  String? _errorMessage;
  
  User? get user => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  
  AuthProvider() {
    _initMockUser();
  }
  
  void _initMockUser() {
    _currentUser = User(
      id: 1,
      email: 'dev@mydigitranslator.com',
      fullName: 'Development User',
      createdAt: DateTime.now(),
    );
    _token = 'dev_mock_token';
  }
  
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = User(
      id: 1,
      email: email,
      fullName: 'Test User',
      createdAt: DateTime.now(),
    );
    _isAuthenticated = true;
    _isLoading = false;
    notifyListeners();
    return true;
  }
  
  Future<bool> register(String email, String password, String fullName) async {
    return true;
  }
  
  Future<bool> isLoggedIn() async {
    return true;
  }
  
  Future<void> loadUser() async {}
  
  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    _isAuthenticated = false;
    notifyListeners();
  }
}
