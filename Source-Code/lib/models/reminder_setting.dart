import 'dart:convert';

class ReminderSetting {
  final String id;
  final int hour;
  final int minute;
  final bool enabled;
  final String label;

  const ReminderSetting({
    required this.id,
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.label,
  });

  ReminderSetting copyWith({
    String? id,
    int? hour,
    int? minute,
    bool? enabled,
    String? label,
  }) {
    return ReminderSetting(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hour': hour,
      'minute': minute,
      'enabled': enabled,
      'label': label,
    };
  }

  factory ReminderSetting.fromMap(Map<String, dynamic> map) {
    return ReminderSetting(
      id: map['id'] as String,
      hour: (map['hour'] as num).toInt(),
      minute: (map['minute'] as num).toInt(),
      enabled: map['enabled'] as bool? ?? true,
      label: (map['label'] as String?)?.trim().isNotEmpty == true
          ? map['label'] as String
          : 'Mindful moment',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ReminderSetting.fromJson(String source) =>
      ReminderSetting.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
