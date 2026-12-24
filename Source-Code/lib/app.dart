import 'package:material_ui/material_ui.dart';

import 'models/meditation_session.dart';
import 'models/reminder_setting.dart';
import 'screens/home_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/reminders_screen.dart';
import 'services/reminder_service.dart';
import 'services/stats_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

class MindfulMinutesApp extends StatelessWidget {
  const MindfulMinutesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final StorageService _storage = const StorageService();
  final StatsService _statsService = const StatsService();
  final ReminderService _reminderService = const ReminderService();

  int _index = 0;
  int _selectedDuration = 2;
  String _selectedMood = 'Calm';
  List<MeditationSession> _sessions = [];
  List<ReminderSetting> _reminders = [];
  bool _loading = true;
  String? _dismissedReminderKey;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final sessions = await _storage.loadSessions();
    final reminders = await _storage.loadReminders();
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _reminders = reminders;
      _loading = false;
    });
  }

  Future<void> _completeSession(int duration, String mood) async {
    final session = MeditationSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startedAt: DateTime.now(),
      durationMinutes: duration,
      mood: mood,
      completed: true,
    );
    final updated = [session, ..._sessions];
    await _storage.saveSessions(updated);
    if (!mounted) return;
    setState(() {
      _sessions = updated;
    });
  }

  Future<void> _saveReminders(List<ReminderSetting> reminders) async {
    reminders.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    await _storage.saveReminders(reminders);
    if (!mounted) return;
    setState(() {
      _reminders = reminders;
    });
  }

  Future<void> _addReminder(ReminderSetting reminder) async {
    await _saveReminders([..._reminders, reminder]);
  }

  Future<void> _toggleReminder(String id, bool enabled) async {
    final updated = _reminders
        .map((r) => r.id == id ? r.copyWith(enabled: enabled) : r)
        .toList();
    await _saveReminders(updated);
  }

  Future<void> _deleteReminder(String id) async {
    final updated = _reminders.where((r) => r.id != id).toList();
    await _saveReminders(updated);
  }

  String? get _activeReminderMessage {
    final due = _reminderService.dueReminders(_reminders);
    if (due.isEmpty) return null;
    final now = DateTime.now();
    final key = '${now.year}-${now.month}-${now.day}-${now.hour}-${due.first.id}';
    if (_dismissedReminderKey == key) return null;
    return _reminderService.friendlyMessage(due.first, now: now);
  }

  void _dismissReminder() {
    final due = _reminderService.dueReminders(_reminders);
    if (due.isEmpty) return;
    final now = DateTime.now();
    setState(() {
      _dismissedReminderKey =
          '${now.year}-${now.month}-${now.day}-${now.hour}-${due.first.id}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = _statsService.buildSummary(_sessions);
    final recent = _statsService.recentSessions(_sessions);
    final reminderMessage = _activeReminderMessage;

    final pages = [
      HomeScreen(
        selectedDuration: _selectedDuration,
        selectedMood: _selectedMood,
        onDurationChanged: (v) => setState(() => _selectedDuration = v),
        onMoodChanged: (v) => setState(() => _selectedMood = v),
        onSessionCompleted: _completeSession,
        reminderMessage: reminderMessage,
        onDismissReminder: _dismissReminder,
      ),
      ProgressScreen(
        summary: summary,
        recentSessions: recent,
        loading: _loading,
      ),
      RemindersScreen(
        reminders: _reminders,
        loading: _loading,
        onAdd: _addReminder,
        onToggle: _toggleReminder,
        onDelete: _deleteReminder,
      ),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.self_improvement_outlined),
            selectedIcon: Icon(Icons.self_improvement),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications),
            label: 'Reminders',
          ),
        ],
      ),
    );
  }
}
