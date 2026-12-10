import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/event_model.dart';
import '../models/user_profile.dart';

/// Local persistence layer (SharedPreferences). Everything is stored as JSON.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kUser = 'user_profile';
  static const _kSession = 'session_active';
  static const _kOnboarded = 'onboarding_done';
  static const _kEvents = 'events';
  static const _kNotifications = 'pref_notifications';
  static const _kReminders = 'pref_reminders';

  static Future<StorageService> create() async =>
      StorageService(await SharedPreferences.getInstance());

  // ---- user / session ----
  UserProfile? loadUser() {
    final raw = _prefs.getString(_kUser);
    if (raw == null) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserProfile user) =>
      _prefs.setString(_kUser, jsonEncode(user.toJson()));

  bool get sessionActive => _prefs.getBool(_kSession) ?? false;
  Future<void> setSessionActive(bool v) => _prefs.setBool(_kSession, v);

  bool get onboardingDone => _prefs.getBool(_kOnboarded) ?? false;
  Future<void> setOnboardingDone(bool v) => _prefs.setBool(_kOnboarded, v);

  // ---- events ----
  List<EventModel> loadEvents() {
    final raw = _prefs.getString(_kEvents);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => EventModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEvents(List<EventModel> events) =>
      _prefs.setString(_kEvents, jsonEncode(events.map((e) => e.toJson()).toList()));

  // ---- settings ----
  bool get notificationsEnabled => _prefs.getBool(_kNotifications) ?? true;
  Future<void> setNotificationsEnabled(bool v) => _prefs.setBool(_kNotifications, v);

  bool get remindersEnabled => _prefs.getBool(_kReminders) ?? true;
  Future<void> setRemindersEnabled(bool v) => _prefs.setBool(_kReminders, v);

  /// Removes every stored value (used by "Clear all data").
  Future<void> clearAll() => _prefs.clear();
}
