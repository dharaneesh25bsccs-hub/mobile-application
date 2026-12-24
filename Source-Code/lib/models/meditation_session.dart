import 'dart:convert';

class MeditationSession {
  final String id;
  final DateTime startedAt;
  final int durationMinutes;
  final String mood;
  final bool completed;

  const MeditationSession({
    required this.id,
    required this.startedAt,
    required this.durationMinutes,
    required this.mood,
    required this.completed,
  });

  MeditationSession copyWith({
    String? id,
    DateTime? startedAt,
    int? durationMinutes,
    String? mood,
    bool? completed,
  }) {
    return MeditationSession(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      mood: mood ?? this.mood,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startedAt': startedAt.toIso8601String(),
      'durationMinutes': durationMinutes,
      'mood': mood,
      'completed': completed,
    };
  }

  factory MeditationSession.fromMap(Map<String, dynamic> map) {
    return MeditationSession(
      id: map['id'] as String,
      startedAt: DateTime.parse(map['startedAt'] as String),
      durationMinutes: (map['durationMinutes'] as num).toInt(),
      mood: map['mood'] as String,
      completed: map['completed'] as bool? ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory MeditationSession.fromJson(String source) =>
      MeditationSession.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
