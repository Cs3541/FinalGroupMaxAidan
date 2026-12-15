import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  const UserProfile({
    required this.username,
    required this.displayName,
    required this.createdAt,
    this.photo,
  });

  const UserProfile.guest()
      : username = null,
        displayName = 'Guest',
        createdAt = null,
        photo = null;

  final String? username;
  final String displayName;
  final DateTime? createdAt;
  final Uint8List? photo;

  bool get isGuest => username == null;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthRepository extends ChangeNotifier {
  static const _accountsKey = 'auth_accounts';
  static const _sessionKey = 'auth_session';
  static const _guestSession = '__guest__';

  Map<String, Map<String, dynamic>> _accounts = {};
  UserProfile? _current;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  UserProfile? get currentUser => _current;
  bool get isSignedIn => _current != null;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _accounts = decoded.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)));
      } catch (_) {
        _accounts = {};
      }
    }
    final session = prefs.getString(_sessionKey);
    if (session == _guestSession) {
      _current = const UserProfile.guest();
    } else if (session != null && _accounts.containsKey(session)) {
      _current = _profileFor(session);
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> createAccount({
    required String username,
    required String displayName,
    required String password,
  }) async {
    final key = username.trim().toLowerCase();
    if (key.length < 3) throw AuthException('Username must be at least 3 characters.');
    if (!RegExp(r'^[a-z0-9_.]+$').hasMatch(key)) {
      throw AuthException('Username can only use letters, numbers, "_" and ".".');
    }
    if (_accounts.containsKey(key)) throw AuthException('That username is already taken.');
    if (password.length < 6) throw AuthException('Password must be at least 6 characters.');

    final salt = _newSalt();
    _accounts[key] = {
      'username': username.trim(),
      'displayName': displayName.trim().isEmpty ? username.trim() : displayName.trim(),
      'salt': salt,
      'hash': _hash(salt, password),
      'createdAt': DateTime.now().toIso8601String(),
      'photo': null,
    };
    await _saveAccounts();
    await _startSession(key);
  }

  Future<void> signIn({required String username, required String password}) async {
    final key = username.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account['hash'] != _hash(account['salt'] as String, password)) {
      throw AuthException('Incorrect username or password.');
    }
    await _startSession(key);
  }

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, _guestSession);
    _current = const UserProfile.guest();
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _current = null;
    notifyListeners();
  }

  Future<void> updateDisplayName(String name) async {
    final key = _requireAccount();
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw AuthException('Name can\'t be empty.');
    _accounts[key]!['displayName'] = trimmed;
    await _saveAccounts();
    _current = _profileFor(key);
    notifyListeners();
  }

  Future<void> updatePhoto(Uint8List? bytes) async {
    final key = _requireAccount();
    _accounts[key]!['photo'] = bytes == null ? null : base64Encode(bytes);
    await _saveAccounts();
    _current = _profileFor(key);
    notifyListeners();
  }

  Future<void> changePassword({required String current, required String next}) async {
    final key = _requireAccount();
    final account = _accounts[key]!;
    if (account['hash'] != _hash(account['salt'] as String, current)) {
      throw AuthException('Current password is incorrect.');
    }
    if (next.length < 6) throw AuthException('New password must be at least 6 characters.');
    final salt = _newSalt();
    account['salt'] = salt;
    account['hash'] = _hash(salt, next);
    await _saveAccounts();
  }

  String _requireAccount() {
    final username = _current?.username;
    if (username == null) throw AuthException('Create an account to change your profile.');
    return username.toLowerCase();
  }

  Future<void> _startSession(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, key);
    _current = _profileFor(key);
    notifyListeners();
  }

  UserProfile _profileFor(String key) {
    final a = _accounts[key]!;
    final photo = a['photo'] as String?;
    return UserProfile(
      username: a['username'] as String,
      displayName: a['displayName'] as String,
      createdAt: DateTime.tryParse(a['createdAt'] as String? ?? ''),
      photo: photo == null ? null : base64Decode(photo),
    );
  }

  Future<void> _saveAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountsKey, jsonEncode(_accounts));
  }

  static String _newSalt() {
    final rng = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => rng.nextInt(256)));
  }

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
