import 'package:material_ui/material_ui.dart';

import '../models/meditation_session.dart';
import '../services/stats_service.dart';
import '../utils/constants.dart';
import '../utils/date_time_utils.dart';
import '../widgets/session_card.dart';
import '../widgets/stat_tile.dart';

class ProgressScreen extends StatelessWidget {
  final StatsSummary summary;
  final List<MeditationSession> recentSessions;
  final bool loading;

  const ProgressScreen({
    super.key,
    required this.summary,
    required this.recentSessions,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lastMeditated = summary.lastMeditatedDate == null
        ? 'No sessions yet'
        : DateTimeUtils.formatDate(summary.lastMeditatedDate!);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'Your progress',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Small moments add up. Keep your practice gentle and consistent.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.05,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                StatTile(
                  label: 'Total minutes',
                  value: '${summary.totalMinutes}',
                  icon: Icons.timer_outlined,
                  color: scheme.primary,
                ),
                StatTile(
                  label: 'Sessions',
                  value: '${summary.totalSessions}',
                  icon: Icons.self_improvement,
                  color: scheme.tertiary,
                ),
                StatTile(
                  label: 'Day streak',
                  value: '${summary.currentStreakDays}',
                  icon: Icons.local_fire_department_outlined,
                  color: Colors.orange,
                ),
                StatTile(
                  label: 'Avg / session',
                  value: summary.totalSessions == 0
                      ? '0'
                      : (summary.totalMinutes / summary.totalSessions)
                          .toStringAsFixed(1),
                  icon: Icons.auto_graph,
                  color: scheme.secondary,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: scheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Last mindful moment',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lastMeditated,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Recent sessions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                if (recentSessions.isNotEmpty)
                  Text(
                    '${recentSessions.length} shown',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (recentSessions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(Icons.spa_outlined, size: 40, color: scheme.primary),
                      const SizedBox(height: 12),
                      Text(
                        'No sessions yet',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Start with just ${AppConstants.durations.first} minute on the Home tab. Your progress will appear here.',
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
              ...recentSessions.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SessionCard(session: s),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
