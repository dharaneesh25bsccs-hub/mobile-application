import 'package:flutter_test/flutter_test.dart';

import 'package:mindful_minutes/models/meditation_session.dart';
import 'package:mindful_minutes/services/stats_service.dart';
import 'package:mindful_minutes/services/reminder_service.dart';
import 'package:mindful_minutes/models/reminder_setting.dart';

MeditationSession session(DateTime at, int minutes, {bool completed = true}) {
  return MeditationSession(
    id: at.millisecondsSinceEpoch.toString(),
    startedAt: at,
    durationMinutes: minutes,
    mood: 'Calm',
    completed: completed,
  );
}

void main() {
  const stats = StatsService();

  test('empty stats when no sessions', () {
    final summary = stats.buildSummary([]);
    expect(summary.totalMinutes, 0);
    expect(summary.totalSessions, 0);
    expect(summary.currentStreakDays, 0);
    expect(summary.lastMeditatedDate, isNull);
  });

  test('computes totals and streak from completed sessions only', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9);
    final yesterday = today.subtract(const Duration(days: 1));
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    final sessions = [
      session(twoDaysAgo, 1),
      session(yesterday, 2),
      session(today, 3),
      session(today.add(const Duration(hours: 1)), 1, completed: false),
    ];

    final summary = stats.buildSummary(sessions);
    expect(summary.totalMinutes, 6);
    expect(summary.totalSessions, 3);
    expect(summary.currentStreakDays, 3);
    expect(summary.lastMeditatedDate, today);
    expect(stats.recentSessions(sessions, limit: 2).length, 2);
  });

  test('dueReminders respects enabled and two-minute window', () {
    const service = ReminderService();
    final now = DateTime(2026, 12, 24, 10, 1);
    final reminders = [
      const ReminderSetting(
          id: 'a', hour: 10, minute: 0, enabled: true, label: 'Class break'),
      const ReminderSetting(
          id: 'b', hour: 15, minute: 0, enabled: true, label: 'Commute'),
      const ReminderSetting(
          id: 'c', hour: 10, minute: 1, enabled: false, label: 'Disabled'),
    ];

    final due = service.dueReminders(reminders, now: now);
    expect(due.length, 1);
    expect(due.first.id, 'a');
    expect(service.friendlyMessage(due.first, now: now), contains('10:00 AM'));
  });
}
