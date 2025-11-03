import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/theme.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  int? _activeMinutes;
  Duration _remaining = Duration.zero;
  Timer? _timer;
  bool _paused = false;

  final List<_Session> _sessions = const [
    _Session(minutes: 3, title: 'Quick reset', steps: ['Breathe in softly', 'Notice your body', 'Let thoughts pass']),
    _Session(minutes: 5, title: 'Mindful focus', steps: ['Follow the breath', 'Name distractions', 'Return gently']),
    _Session(minutes: 10, title: 'Calm awareness', steps: ['Body scan', 'Open awareness', 'Gratitude']),
  ];

  void _startSession(int minutes) {
    setState(() {
      _activeMinutes = minutes;
      _remaining = Duration(minutes: minutes);
      _paused = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_paused) return;
      if (_remaining.inSeconds <= 1) {
        t.cancel();
        setState(() => _remaining = Duration.zero);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session complete. Well done!')));
        }
      } else {
        setState(() => _remaining -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _sessions.firstWhere(
      (s) => s.minutes == _activeMinutes,
      orElse: () => _sessions.first,
    );
    final stepIndex = _activeMinutes == null || _remaining.inSeconds == 0
        ? 0
        : ((_activeMinutes! * 60 - _remaining.inSeconds) ~/ 20) % current.steps.length; // rotate steps ~20s

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.self_improvement, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Mindfulness & meditation', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),

            if (_activeMinutes == null) ...[
              Text('Choose a guided session', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ..._sessions.map((s) => _sessionCard(context, s, isDark)).toList(),
            ] else ...[
              _activeCard(context, current, isDark, stepIndex),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sessionCard(BuildContext context, _Session s, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.play_circle_fill, color: isDark ? DarkModeColors.accent : LightModeColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('${s.minutes} minutes • ${s.steps.join(' • ')}', style: GoogleFonts.inter(fontSize: 13, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
              ],
            ),
          ),
           ElevatedButton(
            onPressed: () => _startSession(s.minutes),
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  Widget _activeCard(BuildContext context, _Session s, bool isDark, int stepIndex) {
    final minutes = _remaining.inMinutes;
    final seconds = _remaining.inSeconds % 60;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(s.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Text('${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}', style: GoogleFonts.inter(fontSize: 40, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(s.steps[stepIndex], style: GoogleFonts.inter(fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => setState(() => _paused = !_paused),
                icon: Icon(_paused ? Icons.play_arrow : Icons.pause, color: Theme.of(context).colorScheme.onPrimary),
                label: Text(_paused ? 'Resume' : 'Pause'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => setState(() {
                  _timer?.cancel();
                  _activeMinutes = null;
                  _remaining = Duration.zero;
                }),
                icon: Icon(Icons.stop, color: Theme.of(context).colorScheme.onPrimary),
                label: const Text('End'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Session {
  final int minutes;
  final String title;
  final List<String> steps;
  const _Session({required this.minutes, required this.title, required this.steps});
}
