import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/user_profile.dart';
import 'storage_service.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Local, on-device authentication.
///
/// This is NOT Firebase. It stores one account on the device (password is
/// salted + SHA-256 hashed) so the app works with no backend configured.
/// See README.md for how to swap this class for Firebase Authentication.
class AuthService {
  AuthService(this._storage);

  final StorageService _storage;

  static const _salt = 'eventora.local.v1';

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('$_salt|${email.toLowerCase().trim()}|$password')).toString();

  UserProfile? get currentUser =>
      _storage.sessionActive ? _storage.loadUser() : null;

  bool get hasAccount => _storage.loadUser() != null;

  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final existing = _storage.loadUser();
    if (existing != null && existing.email.toLowerCase() == email.toLowerCase().trim()) {
      throw AuthException('An account with this email already exists. Please log in.');
    }
    final user = UserProfile(
      name: name.trim(),
      email: email.trim(),
      passwordHash: _hash(email, password),
    );
    await _storage.saveUser(user);
    await _storage.setSessionActive(true);
    return user;
  }

  Future<UserProfile> login({required String email, required String password}) async {
    final user = _storage.loadUser();
    if (user == null) {
      throw AuthException('No account found on this device. Please sign up first.');
    }
    if (user.email.toLowerCase() != email.toLowerCase().trim() ||
        user.passwordHash != _hash(email, password)) {
      throw AuthException('Incorrect email or password.');
    }
    await _storage.setSessionActive(true);
    return user;
  }

  Future<void> logout() => _storage.setSessionActive(false);
}
