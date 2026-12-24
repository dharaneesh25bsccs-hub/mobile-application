import 'package:material_ui/material_ui.dart';

import '../models/meditation_session.dart';
import '../utils/constants.dart';
import '../utils/date_time_utils.dart';

class SessionCard extends StatelessWidget {
  final MeditationSession session;

  const SessionCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final emoji = AppConstants.moodEmoji[session.mood] ?? '🧘';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${session.mood} • ${session.durationMinutes} min',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateTimeUtils.formatDate(session.startedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Icon(Icons.check_circle, color: scheme.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
