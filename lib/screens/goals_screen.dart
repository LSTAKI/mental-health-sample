import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/models/goal.dart';
import 'package:safekeep/services/wellness_storage.dart';
import 'package:safekeep/theme.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final WellnessStorage _storage = WellnessStorage();
  List<Goal> _goals = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _storage.loadGoals();
    setState(() => _goals = items);
  }

  Future<void> _addGoalDialog() async {
    final titleCtrl = TextEditingController();
    DateTime? targetDate;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New goal', style: GoogleFonts.inter()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'e.g., Walk 20 minutes daily')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(targetDate == null ? 'No target date' : 'Target: ${targetDate!.month}/${targetDate!.day}/${targetDate!.year}'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(now.year - 1),
                      lastDate: DateTime(now.year + 5),
                      initialDate: targetDate ?? now,
                    );
                    if (picked != null) {
                      targetDate = picked;
                      (ctx as Element).markNeedsBuild();
                    }
                  },
                  icon: const Icon(Icons.event),
                  label: const Text('Pick date'),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && titleCtrl.text.trim().isNotEmpty) {
      final now = DateTime.now();
      final goal = Goal(
        id: now.microsecondsSinceEpoch.toString(),
        title: titleCtrl.text.trim(),
        targetDate: targetDate,
        createdAt: now,
        updatedAt: now,
      );
      await _storage.upsertGoal(goal);
      await _load();
    }
  }

  Future<void> _toggleComplete(Goal g) async {
    final updated = g.copyWith(completed: !g.completed, updatedAt: DateTime.now());
    await _storage.upsertGoal(updated);
    await _load();
  }

  Future<void> _deleteGoal(Goal g) async {
    await _storage.deleteGoal(g.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = _goals.length;
    final done = _goals.where((g) => g.completed).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _addGoalDialog,
        backgroundColor: isDark ? DarkModeColors.accent : LightModeColors.accent,
        foregroundColor: isDark ? DarkModeColors.onAccent : LightModeColors.onAccent,
        child: const Icon(Icons.add),
      ),
      body: Padding(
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
                  child: Icon(Icons.flag, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Goals', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            if (total > 0)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text('Progress: $done / $total completed')),
                    LinearProgressIndicator(value: total == 0 ? 0 : done / total),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: _goals.isEmpty
                  ? Center(
                      child: Text('No goals yet. Add one to get started!', style: GoogleFonts.inter(color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
                    )
                  : ListView.builder(
                      itemCount: _goals.length,
                      itemBuilder: (context, i) {
                        final g = _goals[i];
                        return Dismissible(
                          key: ValueKey(g.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            color: isDark ? DarkModeColors.danger : LightModeColors.danger,
                            child: Icon(Icons.delete, color: isDark ? DarkModeColors.onDanger : LightModeColors.onDanger),
                          ),
                          onDismissed: (_) => _deleteGoal(g),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
                            ),
                            child: Row(
                              children: [
                                Checkbox(value: g.completed, onChanged: (_) => _toggleComplete(g)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(g.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, decoration: g.completed ? TextDecoration.lineThrough : null)),
                                      if (g.targetDate != null)
                                        Text('Target: ${g.targetDate!.month}/${g.targetDate!.day}/${g.targetDate!.year}', style: GoogleFonts.inter(fontSize: 12, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
                                    ],
                                  ),
                                ),
                                IconButton(onPressed: () => _deleteGoal(g), icon: const Icon(Icons.delete_outline)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
