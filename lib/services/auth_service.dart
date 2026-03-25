import 'dart:async';

class AppUser {
  final String id;
  final String email;
  final String name;

  AppUser({required this.id, required this.email, required this.name});
}

class AuthService {
  final StreamController<AppUser?> _controller = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  AuthService() {
    _controller.add(null);
  }

  Stream<AppUser?> get authStateChanges => _controller.stream;

  AppUser? get currentUser => _currentUser;

  Future<bool> signInWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = AppUser(id: '1', email: email, name: 'Demo User');
    _controller.add(_currentUser);
    return true;
  }

  Future<bool> registerWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = AppUser(id: '1', email: email, name: 'New User');
    _controller.add(_currentUser);
    return true;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}