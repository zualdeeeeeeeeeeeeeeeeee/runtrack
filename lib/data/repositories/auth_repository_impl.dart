import 'dart:convert';
import '../../domain/models/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/shared_prefs_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SharedPrefsService _prefsService;
  static const String _userKey = 'current_user';

  AuthRepositoryImpl(this._prefsService);

  @override
  Future<User?> getCurrentUser() async {
    final userJson = _prefsService.getString(_userKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  @override
  Future<User> login(String email, String password) async {
    // Mock login logic
    await Future.delayed(const Duration(seconds: 1));
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email dan password harus diisi');
    }
    
    // Create mock user
    final user = User(id: '1', fullName: 'Pelari RunTrack', email: email);
    await _prefsService.setString(_userKey, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<User> register(String fullName, String email, String password) async {
    // Mock register logic
    await Future.delayed(const Duration(seconds: 1));
    if (fullName.isEmpty || email.isEmpty || password.isEmpty) {
      throw Exception('Semua field harus diisi');
    }
    
    final user = User(id: '1', fullName: fullName, email: email);
    await _prefsService.setString(_userKey, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    await _prefsService.remove(_userKey);
  }
}
