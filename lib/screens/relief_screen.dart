import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/services/wellness_storage.dart';
import 'package:safekeep/theme.dart';

class ReliefScreen extends StatefulWidget {
  const ReliefScreen({super.key});

  @override
  State<ReliefScreen> createState() => _ReliefScreenState();
}

class _ReliefScreenState extends State<ReliefScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _phaseTimer;
  final WellnessStorage _storage = WellnessStorage();
  Set<String> _doneToday = {};
  String _phase = 'Ready';
  bool _running = false;

  final List<_SelfCareItem> _items = const [
    _SelfCareItem(id: 'water', title: 'Drink a glass of water 💧'),
    _SelfCareItem(id: 'stretch', title: 'Stretch for 2 minutes 🧘'),
    _SelfCareItem(id: 'walk', title: 'Take a 5-minute walk 🚶'),
    _SelfCareItem(id: 'journal', title: 'Journal a quick thought ✍️'),
    _SelfCareItem(id: 'ground', title: '5-4-3-2-1 grounding 👀👂👋👃👅'),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _loadDone();
  }

  Future<void> _loadDone() async {
    final set = await _storage.loadSelfCareDone(DateTime.now());
    setState(() => _doneToday = set);
  }

  @override
  void dispose() {
    _controller.dispose();
    _phaseTimer?.cancel();
    super.dispose();
  }

  void _startBreathing() {
    setState(() => _running = true);
    _controller.repeat(reverse: true);
    _phase = 'Inhale';
    _phaseTimer?.cancel();
    int step = 0; // 0 inhale, 1 hold, 2 exhale, 3 hold
    _phaseTimer = Timer.periodic(const Duration(seconds: 4), (t) {
      setState(() {
        step = (step + 1) % 4;
        switch (step) {
          case 0:
            _phase = 'Inhale';
            break;
          case 1:
            _phase = 'Hold';
            break;
          case 2:
            _phase = 'Exhale';
            break;
          case 3:
            _phase = 'Hold';
            break;
        }
      });
    });
  }

  void _stopBreathing() {
    setState(() {
      _running = false;
      _phase = 'Ready';
    });
    _controller.stop();
    _phaseTimer?.cancel();
  }

  Future<void> _toggleItem(String id, bool value) async {
    final newSet = {..._doneToday};
    if (value) {
      newSet.add(id);
    } else {
      newSet.remove(id);
    }
    setState(() => _doneToday = newSet);
    await _storage.saveSelfCareDone(DateTime.now(), newSet);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                  child: Icon(Icons.spa, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Stress relief & self-care', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),

            // Breathing card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('Box breathing 4-4-4-4', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Center(
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: isDark ? DarkModeColors.accent : LightModeColors.accent, width: 2),
                        ),
                        child: Center(
                          child: Text(_phase, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _running ? null : _startBreathing,
                        icon: Icon(Icons.play_arrow, color: Theme.of(context).colorScheme.onPrimary),
                        label: const Text('Start'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _running ? _stopBreathing : null,
                        icon: Icon(Icons.stop, color: Theme.of(context).colorScheme.onPrimary),
                        label: const Text('Stop'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Self-care checklist
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Today\'s self-care', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ..._items.map((it) => CheckboxListTile(
                        value: _doneToday.contains(it.id),
                        onChanged: (v) => _toggleItem(it.id, v ?? false),
                        title: Text(it.title),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelfCareItem {
  final String id;
  final String title;
  const _SelfCareItem({required this.id, required this.title});
}
