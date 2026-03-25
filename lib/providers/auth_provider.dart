import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  late final AuthService _authService;
  AppUser? _currentUser;

  AuthProvider() {
    _authService = AuthService();
    _currentUser = _authService.currentUser;
  }

  AppUser? get currentUser => _currentUser;
  Stream<AppUser?> get authStateChanges => _authService.authStateChanges;

  Future<bool> signInWithEmail(String email, String password) async {
    final result = await _authService.signInWithEmail(email, password);
    _currentUser = _authService.currentUser;
    notifyListeners();
    return result;
  }

  Future<bool> registerWithEmail(String email, String password) async {
    final result = await _authService.registerWithEmail(email, password);
    _currentUser = _authService.currentUser;
    notifyListeners();
    return result;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }
}

// Legacy: keep for backward compatibility
final authService = AuthService();
