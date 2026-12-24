import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import '../utils/date_time_utils.dart';

class SessionPlayerScreen extends StatefulWidget {
  final int durationMinutes;
  final String mood;

  const SessionPlayerScreen({
    super.key,
    required this.durationMinutes,
    required this.mood,
  });

  @override
  State<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends State<SessionPlayerScreen>
    with SingleTickerProviderStateMixin {
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = true;
  bool _completed = false;
  late final AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationMinutes * 60;
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _completed = true;
        });
      } else {
        setState(() {
          _remainingSeconds--;
        });
      }
    });
  }

  void _togglePause() {
    if (_completed) return;
    setState(() {
      _isRunning = !_isRunning;
    });
    if (_isRunning) {
      _startTimer();
      _breathController.repeat(reverse: true);
    } else {
      _timer?.cancel();
      _breathController.stop();
    }
  }

  Future<void> _confirmLeave() async {
    if (_completed) {
      Navigator.of(context).pop(true);
      return;
    }
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this session?'),
        content: const Text(
          'Your session is not finished yet. If you leave now, it will not be counted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (shouldLeave == true && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalSeconds = widget.durationMinutes * 60;
    final progress = totalSeconds == 0
        ? 0.0
        : (_remainingSeconds / totalSeconds).clamp(0.0, 1.0);
    final message = AppConstants.moodMessages[widget.mood] ?? 'Breathe gently.';
    final emoji = AppConstants.moodEmoji[widget.mood] ?? '🧘';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Session'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmLeave,
            tooltip: 'Close session',
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  '$emoji ${widget.mood} • ${widget.durationMinutes} min',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _completed ? 'Session complete' : 'Take a gentle pause',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _breathController,
                      builder: (context, child) {
                        final scale = 0.92 + (_breathController.value * 0.16);
                        return Transform.scale(
                          scale: _completed ? 1.0 : scale,
                          child: child,
                        );
                      },
                      child: Container(
                        width: math.min(MediaQuery.of(context).size.width * 0.7, 280),
                        height: math.min(MediaQuery.of(context).size.width * 0.7, 280),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              scheme.primaryContainer,
                              scheme.secondaryContainer.withValues(alpha: 0.75),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.15),
                              blurRadius: 30,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 220,
                              height: 220,
                              child: CircularProgressIndicator(
                                value: 1 - progress,
                                strokeWidth: 8,
                                backgroundColor: scheme.surface.withValues(alpha: 0.5),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  DateTimeUtils.formatDurationSeconds(_remainingSeconds),
                                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _completed
                                      ? 'Well done'
                                      : (_isRunning ? 'Breathe in… breathe out' : 'Paused'),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.self_improvement, color: scheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                if (_completed)
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Save & finish'),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _confirmLeave,
                          icon: const Icon(Icons.close),
                          label: const Text('Cancel'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _togglePause,
                          icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow_rounded),
                          label: Text(_isRunning ? 'Pause' : 'Resume'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
