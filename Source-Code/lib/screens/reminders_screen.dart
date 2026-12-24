import 'package:material_ui/material_ui.dart';

import '../models/reminder_setting.dart';
import '../utils/date_time_utils.dart';

class RemindersScreen extends StatelessWidget {
  final List<ReminderSetting> reminders;
  final bool loading;
  final Future<void> Function(ReminderSetting reminder) onAdd;
  final Future<void> Function(String id, bool enabled) onToggle;
  final Future<void> Function(String id) onDelete;

  const RemindersScreen({
    super.key,
    required this.reminders,
    required this.loading,
    required this.onAdd,
    required this.onToggle,
    required this.onDelete,
  });

  Future<void> _showAddDialog(BuildContext context) async {
    final labelController = TextEditingController(text: 'Mindful moment');
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

    final result = await showDialog<ReminderSetting>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Add gentle reminder'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose a time that fits your day â€” a class break, commute, or work pause.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: labelController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Reminder label',
                      hintText: 'e.g. Class break',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                        helpText: 'Select reminder time',
                      );
                      if (picked != null) {
                        setModalState(() => selectedTime = picked);
                      }
                    },
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      'Time: ${DateTimeUtils.formatTimeOfDay(selectedTime.hour, selectedTime.minute)}',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final label = labelController.text.trim().isEmpty
                        ? 'Mindful moment'
                        : labelController.text.trim();
                    Navigator.of(context).pop(
                      ReminderSetting(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        hour: selectedTime.hour,
                        minute: selectedTime.minute,
                        enabled: true,
                        label: label,
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    labelController.dispose();
    if (result != null) {
      await onAdd(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'Gentle reminders',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pick moments that work for you. Weâ€™ll keep reminders kind and low-pressure.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.favorite_border, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'MindfulMinutes reminders are meant to feel supportive. Add a few times that naturally fit your routine.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: loading ? null : () => _showAddDialog(context),
            icon: const Icon(Icons.add_alarm),
            label: const Text('Add reminder time'),
          ),
          const SizedBox(height: 20),
          Text(
            'Your reminder times',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (reminders.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.notifications_none, size: 40, color: scheme.primary),
                    const SizedBox(height: 12),
                    Text(
                      'No reminders yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add a reminder for a class break, commute, or any moment you want a mindful pause.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...reminders.map(
              (reminder) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: ListTile(
                      contentPadding: const EdgeInsets.only(left: 8, right: 4),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: reminder.enabled
                              ? scheme.primaryContainer
                              : scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.alarm,
                          color: reminder.enabled
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      title: Text(
                        DateTimeUtils.formatTimeOfDay(reminder.hour, reminder.minute),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        reminder.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Switch.adaptive(
                            value: reminder.enabled,
                            onChanged: (v) => onToggle(reminder.id, v),
                          ),
                          IconButton(
                            tooltip: 'Delete reminder',
                            onPressed: () => onDelete(reminder.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Tip: On Android, keep the app installed and allow notifications for best results. On web, reminders appear as gentle in-app prompts while the app is open.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
