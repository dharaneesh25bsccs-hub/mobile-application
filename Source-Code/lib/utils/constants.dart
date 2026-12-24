class AppConstants {
  static const String appName = 'MindfulMinutes';
  static const String sessionsKey = 'mindful_sessions';
  static const String remindersKey = 'mindful_reminders';

  static const List<int> durations = [1, 2, 3];
  static const List<String> moods = [
    'Calm',
    'Focused',
    'Stressed',
    'Sleepy',
    'Energized',
  ];

  static const Map<String, String> moodMessages = {
    'Calm': 'Settle in and enjoy a quiet moment.',
    'Focused': 'Clear your mind and reset your attention.',
    'Stressed': 'Let go of tension, one breath at a time.',
    'Sleepy': 'Gently recharge with a mindful pause.',
    'Energized': 'Channel your energy into calm awareness.',
  };

  static const Map<String, String> moodEmoji = {
    'Calm': '🌿',
    'Focused': '🎯',
    'Stressed': '🌤️',
    'Sleepy': '🌙',
    'Energized': '⚡',
  };
}
