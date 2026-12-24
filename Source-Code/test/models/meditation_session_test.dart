import 'package:flutter_test/flutter_test.dart';

import 'package:mindful_minutes/models/meditation_session.dart';
import 'package:mindful_minutes/models/reminder_setting.dart';

void main() {
  test('MeditationSession JSON round trip', () {
    final started = DateTime(2026, 12, 24, 9, 30);
    final original = MeditationSession(
      id: 's1',
      startedAt: started,
      durationMinutes: 2,
      mood: 'Calm',
      completed: true,
    );

    final decoded = MeditationSession.fromJson(original.toJson());
    expect(decoded.id, 's1');
    expect(decoded.startedAt, started);
    expect(decoded.durationMinutes, 2);
    expect(decoded.mood, 'Calm');
    expect(decoded.completed, isTrue);
  });

  test('ReminderSetting JSON round trip and defaults', () {
    final original = ReminderSetting(
      id: 'r1',
      hour: 14,
      minute: 15,
      enabled: false,
      label: 'Class break',
    );

    final decoded = ReminderSetting.fromJson(original.toJson());
    expect(decoded.hour, 14);
    expect(decoded.minute, 15);
    expect(decoded.enabled, isFalse);
    expect(decoded.label, 'Class break');

    final fromMap = ReminderSetting.fromMap({
      'id': 'r2',
      'hour': 8,
      'minute': 0,
      'label': '',
    });
    expect(fromMap.label, 'Mindful moment');
    expect(fromMap.enabled, isTrue);
  });
}
