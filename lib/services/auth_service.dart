import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

/// Authentification locale basée sur SharedPreferences.
/// Les mots de passe sont stockés hachés (SHA-256).
class AuthService {
  static const _usersKey = 'users';
  static const _sessionKey = 'session';

  static String _hash(String pw) => sha256.convert(utf8.encode(pw)).toString();

  static String? validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email obligatoire';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Email invalide';
  }

  static String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Mot de passe obligatoire';
    if (v.length < 6) return 'Minimum 6 caractères';
    return null;
  }

  static Map<String, dynamic> _users(SharedPreferences prefs) =>
      Map<String, dynamic>.from(jsonDecode(prefs.getString(_usersKey) ?? '{}'));

  static Future<String> register(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw AuthException('Cet email est déjà utilisé');
    }
    users[key] = _hash(password);
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_sessionKey, key);
    return key;
  }

  static Future<String> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    if (!users.containsKey(key)) {
      throw AuthException('Utilisateur introuvable');
    }
    if (users[key] != _hash(password)) {
      throw AuthException('Mot de passe incorrect');
    }
    await prefs.setString(_sessionKey, key);
    return key;
  }

  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
