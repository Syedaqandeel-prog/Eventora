import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._storage) : _auth = AuthService(_storage) {
    _user = _auth.currentUser;
    _notifications = _storage.notificationsEnabled;
    _reminders = _storage.remindersEnabled;
  }

  final StorageService _storage;
  final AuthService _auth;

  UserProfile? _user;
  bool _notifications = true;
  bool _reminders = true;

  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get onboardingDone => _storage.onboardingDone;
  bool get hasAccount => _auth.hasAccount;
  bool get notificationsEnabled => _notifications;
  bool get remindersEnabled => _reminders;

  String get firstName {
    final n = _user?.name.trim() ?? '';
    return n.isEmpty ? 'there' : n.split(RegExp(r'\s+')).first;
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboardingDone(true);
    notifyListeners();
  }

  Future<void> signUp(String name, String email, String password) async {
    _user = await _auth.signUp(name: name, email: email, password: password);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _user = await _auth.login(email: email, password: password);
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? email, String? avatarPath}) async {
    final u = _user;
    if (u == null) return;
    if (name != null) u.name = name.trim();
    if (email != null) u.email = email.trim();
    if (avatarPath != null) u.avatarPath = avatarPath;
    await _storage.saveUser(u);
    notifyListeners();
  }

  Future<void> setNotifications(bool v) async {
    _notifications = v;
    await _storage.setNotificationsEnabled(v);
    notifyListeners();
  }

  Future<void> setReminders(bool v) async {
    _reminders = v;
    await _storage.setRemindersEnabled(v);
    notifyListeners();
  }
}
