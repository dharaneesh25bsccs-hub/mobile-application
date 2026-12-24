import '../models/reminder_setting.dart';
import '../utils/date_time_utils.dart';

class ReminderService {
  const ReminderService();

  List<ReminderSetting> dueReminders(
    List<ReminderSetting> reminders, {
    DateTime? now,
    int windowMinutes = 2,
  }) {
    final current = now ?? DateTime.now();
    return reminders.where((r) {
      if (!r.enabled) return false;
      final reminderMinutes = r.hour * 60 + r.minute;
      final currentMinutes = current.hour * 60 + current.minute;
      final diff = (currentMinutes - reminderMinutes).abs();
      return diff <= windowMinutes;
    }).toList();
  }

  String friendlyMessage(ReminderSetting reminder, {DateTime? now}) {
    final time = DateTimeUtils.formatTimeOfDay(reminder.hour, reminder.minute);
    return '${reminder.label} • $time — take a mindful minute for yourself.';
  }
}
