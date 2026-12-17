import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

class AuthResult {
  final bool ok;
  final String? error;
  final UserProfile? user;
  const AuthResult.success(this.user) : ok = true, error = null;
  const AuthResult.failure(this.error) : ok = false, user = null;
}

/// Swap [LocalAuthRepository] for an implementation that calls your backend
/// (REST / Firebase Auth) — the rest of the app only talks to this interface.
abstract class AuthRepository {
  Future<AuthResult> signIn(String id, String password);
  Future<AuthResult> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  });
  Future<AuthResult> resetPassword(String id);
}

/// Device-local demo implementation (NOT secure — for development only).
class LocalAuthRepository implements AuthRepository {
  static const _key = 'accounts_v1';

  Future<List<Map<String, dynamic>>> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) {
      return [
        {
          'name': 'Demo User',
          'phone': '9876543210',
          'email': 'demo@spicemart.com',
          'password': '123456',
        },
      ];
    }
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _save(List<Map<String, dynamic>> l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(l));
  }

  String _norm(String s) => s.trim().toLowerCase().replaceAll(' ', '');

  @override
  Future<AuthResult> signIn(String id, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final all = await _load();
    final q = _norm(id).replaceFirst('+91', '');
    for (final a in all) {
      final match = _norm(a['email']) == q || _norm(a['phone']) == q;
      if (match) {
        if (a['password'] == password) {
          return AuthResult.success(
            UserProfile(name: a['name'], phone: a['phone'], email: a['email']),
          );
        }
        return const AuthResult.failure('Incorrect password');
      }
    }
    return const AuthResult.failure('No account found. Please create one.');
  }

  @override
  Future<AuthResult> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final all = await _load();
    for (final a in all) {
      if (_norm(a['email']) == _norm(email)) {
        return const AuthResult.failure('This email is already registered');
      }
      if (_norm(a['phone']) == _norm(phone)) {
        return const AuthResult.failure(
          'This mobile number is already registered',
        );
      }
    }
    all.add({
      'name': name,
      'phone': phone,
      'email': email.trim(),
      'password': password,
    });
    await _save(all);
    return AuthResult.success(
      UserProfile(name: name, phone: phone, email: email.trim()),
    );
  }

  @override
  Future<AuthResult> resetPassword(String id) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final all = await _load();
    final q = _norm(id).replaceFirst('+91', '');
    final found = all.any(
      (a) => _norm(a['email']) == q || _norm(a['phone']) == q,
    );
    return found
        ? const AuthResult.success(null)
        : const AuthResult.failure('No account found with these details');
  }
}
