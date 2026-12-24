import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meditation_session.dart';
import '../models/reminder_setting.dart';
import '../utils/constants.dart';

class StorageService {
  const StorageService();

  Future<List<MeditationSession>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.sessionsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final sessions = decoded
        .map((e) => MeditationSession.fromMap(e as Map<String, dynamic>))
        .toList();
    sessions.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return sessions;
  }

  Future<void> saveSessions(List<MeditationSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map((s) => s.toMap()).toList());
    await prefs.setString(AppConstants.sessionsKey, encoded);
  }

  Future<void> addSession(MeditationSession session) async {
    final sessions = await loadSessions();
    sessions.insert(0, session);
    await saveSessions(sessions);
  }

  Future<List<ReminderSetting>> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.remindersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final reminders = decoded
        .map((e) => ReminderSetting.fromMap(e as Map<String, dynamic>))
        .toList();
    reminders.sort((a, b) {
      final aMinutes = a.hour * 60 + a.minute;
      final bMinutes = b.hour * 60 + b.minute;
      return aMinutes.compareTo(bMinutes);
    });
    return reminders;
  }

  Future<void> saveReminders(List<ReminderSetting> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(reminders.map((r) => r.toMap()).toList());
    await prefs.setString(AppConstants.remindersKey, encoded);
  }
}
