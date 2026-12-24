import '../models/meditation_session.dart';
import '../utils/date_time_utils.dart';

class StatsSummary {
  final int totalMinutes;
  final int totalSessions;
  final int currentStreakDays;
  final DateTime? lastMeditatedDate;

  const StatsSummary({
    required this.totalMinutes,
    required this.totalSessions,
    required this.currentStreakDays,
    required this.lastMeditatedDate,
  });

  static const empty = StatsSummary(
    totalMinutes: 0,
    totalSessions: 0,
    currentStreakDays: 0,
    lastMeditatedDate: null,
  );
}

class StatsService {
  const StatsService();

  StatsSummary buildSummary(List<MeditationSession> sessions) {
    final completed = sessions.where((s) => s.completed).toList();
    if (completed.isEmpty) return StatsSummary.empty;

    final totalMinutes = completed.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    final totalSessions = completed.length;
    final dates = completed.map((s) => s.startedAt).toList();
    final streak = DateTimeUtils.calculateStreak(dates);
    dates.sort((a, b) => b.compareTo(a));

    return StatsSummary(
      totalMinutes: totalMinutes,
      totalSessions: totalSessions,
      currentStreakDays: streak,
      lastMeditatedDate: dates.first,
    );
  }

  List<MeditationSession> recentSessions(
    List<MeditationSession> sessions, {
    int limit = 10,
  }) {
    final completed = sessions.where((s) => s.completed).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    if (completed.length <= limit) return completed;
    return completed.take(limit).toList();
  }
}
