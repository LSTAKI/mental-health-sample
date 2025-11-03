import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/models/mood_entry.dart';
import 'package:safekeep/services/wellness_storage.dart';
import 'package:safekeep/theme.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  final WellnessStorage _storage = WellnessStorage();
  final TextEditingController _noteController = TextEditingController();
  int _selectedMood = 3;
  List<MoodEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _storage.loadMoodEntries();
    setState(() => _entries = items);
  }

  Future<void> _saveMood() async {
    final today = DateTime.now();
    final entry = MoodEntry(date: today, mood: _selectedMood, note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim());
    await _storage.addOrUpdateMoodEntry(entry);
    _noteController.clear();
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mood saved for today')));
    }
  }

  List<MoodEntry> _last7() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final Map<DateTime, int?> map = {for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i): null};
    for (final e in _entries) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      if (map.containsKey(d)) map[d] = e.mood;
    }
    return map.entries
        .map((e) => MoodEntry(date: e.key, mood: e.value ?? 0, note: null))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final last7 = _last7();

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
                  child: Icon(Icons.mood, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Mood Tracker', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),

            // Mood picker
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
                  Text('How do you feel today?', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    children: [
                      _moodChip(1, '😞'),
                      _moodChip(2, '🙁'),
                      _moodChip(3, '😐'),
                      _moodChip(4, '🙂'),
                      _moodChip(5, '😄'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(hintText: 'Add a note (optional)'),
                  ),
                  const SizedBox(height: 12),
                    Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _saveMood,
                        icon: Icon(Icons.save, color: Theme.of(context).colorScheme.onPrimary),
                      label: const Text('Save today'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Chart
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
                  Text('Last 7 days', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: 5,
                        gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: isDark ? DarkModeColors.accent : LightModeColors.accent,
                            barWidth: 3,
                            dotData: FlDotData(show: true),
                            spots: [
                              for (int i = 0; i < last7.length; i++) FlSpot(i.toDouble(), (last7[i].mood).toDouble()),
                            ],
                          ),
                        ],
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= last7.length) return const SizedBox.shrink();
                              final d = last7[idx].date;
                              return Text('${d.month}/${d.day}', style: const TextStyle(fontSize: 10));
                            }),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // History
            Text('Recent entries', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._entries.reversed.take(10).map((e) => _historyTile(e, isDark)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _moodChip(int value, String emoji) {
    final isSelected = _selectedMood == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(emoji, style: const TextStyle(fontSize: 16)),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedMood = value),
      selectedColor: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.2),
      backgroundColor: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      showCheckmark: false,
    );
  }

  Widget _historyTile(MoodEntry e, bool isDark) {
    final labels = {1: 'Very low', 2: 'Low', 3: 'Neutral', 4: 'Good', 5: 'Great', 0: 'No entry'};
    final d = DateTime(e.date.year, e.date.month, e.date.day);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
      ),
      child: Row(
        children: [
          Text(_emojiFor(e.mood), style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${d.month}/${d.day}/${d.year}', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(labels[e.mood]!, style: GoogleFonts.inter(fontSize: 13, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
                if ((e.note ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(e.note!, style: GoogleFonts.inter(fontSize: 13)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _emojiFor(int mood) {
    switch (mood) {
      case 1:
        return '😞';
      case 2:
        return '🙁';
      case 3:
        return '😐';
      case 4:
        return '🙂';
      case 5:
        return '😄';
      default:
        return '•';
    }
  }
}
