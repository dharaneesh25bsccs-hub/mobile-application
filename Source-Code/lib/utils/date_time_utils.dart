class DateTimeUtils {
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final m = months[dt.month - 1];
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$m ${dt.day}, ${dt.year} • $hour:$minute $ampm';
  }

  static String formatTimeOfDay(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ampm';
  }

  static String formatDurationSeconds(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static int calculateStreak(List<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;
    final uniqueDays = completedDates
        .map(dateOnly)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    if (uniqueDays.first != today && uniqueDays.first != yesterday) {
      return 0;
    }

    var streak = 1;
    for (var i = 0; i < uniqueDays.length - 1; i++) {
      final diff = uniqueDays[i].difference(uniqueDays[i + 1]).inDays;
      if (diff == 1) {
        streak++;
      } else if (diff == 0) {
        continue;
      } else {
        break;
      }
    }
    return streak;
  }
}
