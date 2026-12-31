import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class RegisteredUser {
  final String name;
  final String email;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  const RegisteredUser({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RegisteredUser.fromJson(Map<String, dynamic> json) => RegisteredUser(
        name: json['name'] as String,
        email: json['email'] as String,
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ?? DateTime.now(),
      );
}

class AuthResult {
  final bool success;
  final String? error;
  final RegisteredUser? user;

  const AuthResult._({required this.success, this.error, this.user});

  factory AuthResult.ok(RegisteredUser user) => AuthResult._(success: true, user: user);
  factory AuthResult.fail(String error) => AuthResult._(success: false, error: error);
}

class AuthService {
  static const _usersKey = 'subtitle_studio_users_v1';
  static const _activeEmailKey = 'subtitle_studio_active_user_v1';

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers();
    if (users.any((u) => u.email == normalizedEmail)) {
      return AuthResult.fail('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final user = RegisteredUser(
      name: name.trim(),
      email: normalizedEmail,
      salt: salt,
      passwordHash: hash,
      createdAt: DateTime.now(),
    );

    users.add(user);
    await _saveUsers(users);
    await _setActiveEmail(normalizedEmail);
    return AuthResult.ok(user);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers();
    final user = users.where((u) => u.email == normalizedEmail).firstOrNull;
    if (user == null) {
      return AuthResult.fail('No account found for this email.');
    }

    final candidate = _hashPassword(password, user.salt);
    if (candidate != user.passwordHash) {
      return AuthResult.fail('Incorrect password. Please try again.');
    }

    await _setActiveEmail(normalizedEmail);
    return AuthResult.ok(user);
  }

  Future<List<RegisteredUser>> _loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_usersKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => RegisteredUser.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveUsers(List<RegisteredUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  Future<void> _setActiveEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeEmailKey, email);
  }

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Salted iterative hash so plain-text passwords are never stored on disk.
  static String _hashPassword(String password, String salt) {
    var bytes = utf8.encode('$salt::$password::subtitle_studio');
    for (var round = 0; round < 1000; round++) {
      var h1 = 0x811c9dc5;
      var h2 = 0x9e3779b9;
      for (final b in bytes) {
        h1 ^= b;
        h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
        h2 = ((h2 ^ (b + round)) * 0x85ebca6b) & 0xFFFFFFFF;
      }
      bytes = utf8.encode(
        '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}:$salt:$round',
      );
    }
    return base64UrlEncode(bytes);
  }
}
