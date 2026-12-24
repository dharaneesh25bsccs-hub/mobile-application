import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import '../widgets/duration_selector.dart';
import '../widgets/gentle_reminder_banner.dart';
import '../widgets/mood_chip.dart';
import 'session_player_screen.dart';

class HomeScreen extends StatelessWidget {
  final int selectedDuration;
  final String selectedMood;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String> onMoodChanged;
  final Future<void> Function(int duration, String mood) onSessionCompleted;
  final String? reminderMessage;
  final VoidCallback? onDismissReminder;

  const HomeScreen({
    super.key,
    required this.selectedDuration,
    required this.selectedMood,
    required this.onDurationChanged,
    required this.onMoodChanged,
    required this.onSessionCompleted,
    this.reminderMessage,
    this.onDismissReminder,
  });

  Future<void> _startSession(BuildContext context) async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SessionPlayerScreen(
          durationMinutes: selectedDuration,
          mood: selectedMood,
        ),
      ),
    );
    if (completed == true) {
      await onSessionCompleted(selectedDuration, selectedMood);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Nice work — $selectedDuration mindful minute${selectedDuration == 1 ? '' : 's'} completed.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final moodMessage = AppConstants.moodMessages[selectedMood] ?? '';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'MindfulMinutes',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'A small pause can change your whole day.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          if (reminderMessage != null) ...[
            GentleReminderBanner(
              message: reminderMessage!,
              onDismiss: onDismissReminder,
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How much time do you have?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose a 1–3 minute micro-meditation.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  DurationSelector(
                    durations: AppConstants.durations,
                    selected: selectedDuration,
                    onSelected: onDurationChanged,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you feeling?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pick a mood so your pause fits the moment.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: AppConstants.moods.map((mood) {
                      return MoodChip(
                        mood: mood,
                        emoji: AppConstants.moodEmoji[mood] ?? '🧘',
                        selected: selectedMood == mood,
                        onTap: () => onMoodChanged(mood),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  scheme.primaryContainer,
                  scheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppConstants.moodEmoji[selectedMood] ?? '🧘'} $selectedMood pause',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  moodMessage,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '$selectedDuration minute${selectedDuration == 1 ? '' : 's'} • gentle, no pressure',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => _startSession(context),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start session'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
