import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/models/profile.dart';
import 'package:safekeep/models/goal.dart';
import 'package:safekeep/models/mood_entry.dart';
import 'package:safekeep/services/wellness_storage.dart';
import 'package:safekeep/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final WellnessStorage _storage = WellnessStorage();
  Profile _profile = const Profile(name: 'You');
  List<MoodEntry> _moods = [];
  List<Goal> _goals = [];
  Set<String> _selfCareDone = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await _storage.loadProfile();
    final moods = await _storage.loadMoodEntries();
    final goals = await _storage.loadGoals();
    final todayDone = await _storage.loadSelfCareDone(DateTime.now());
    setState(() {
      _profile = p;
      _moods = moods;
      _goals = goals;
      _selfCareDone = todayDone;
    });
  }

  double _averageMoodLast7() {
    if (_moods.isEmpty) return 0;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    final last7 = _moods.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return d.isAfter(start.subtract(const Duration(days: 1))) && d.isBefore(DateTime(now.year, now.month, now.day).add(const Duration(days: 1)));
    }).toList();
    if (last7.isEmpty) return 0;
    final sum = last7.fold<int>(0, (acc, e) => acc + e.mood);
    return sum / last7.length;
  }

  Future<void> _editProfile() async {
    final nameCtrl = TextEditingController(text: _profile.name);
    final pronounsCtrl = TextEditingController(text: _profile.pronouns ?? '');
    final bioCtrl = TextEditingController(text: _profile.bio ?? '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, color: isDark ? DarkModeColors.accent : LightModeColors.accent),
                    const SizedBox(width: 12),
                    Text('Edit profile', style: Theme.of(ctx).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name', hintText: 'Your name')),
                const SizedBox(height: 12),
                TextField(controller: pronounsCtrl, decoration: const InputDecoration(labelText: 'Pronouns', hintText: 'e.g., she/her, he/him, they/them')),
                const SizedBox(height: 12),
                TextField(controller: bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio', hintText: 'Tell us a bit about you')),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: Icon(Icons.save, color: Theme.of(ctx).colorScheme.onPrimary),
                      label: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (ok == true) {
      final updated = _profile.copyWith(
        name: nameCtrl.text.trim().isEmpty ? _profile.name : nameCtrl.text.trim(),
        pronouns: pronounsCtrl.text.trim().isEmpty ? null : pronounsCtrl.text.trim(),
        bio: bioCtrl.text.trim().isEmpty ? null : bioCtrl.text.trim(),
      );
      await _storage.saveProfile(updated);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avgMood = _averageMoodLast7();
    final totalGoals = _goals.length;
    final doneGoals = _goals.where((g) => g.completed).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
              ),
              child: Row(
                children: [
                  _avatarCircle(_profile.name, isDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_profile.name, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
                        if ((_profile.pronouns ?? '').isNotEmpty)
                          Text(_profile.pronouns!, style: GoogleFonts.inter(fontSize: 13, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
                        if ((_profile.bio ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(_profile.bio!, style: GoogleFonts.inter(fontSize: 13)),
                        ],
                      ],
                    ),
                  ),
                  IconButton(onPressed: _editProfile, icon: const Icon(Icons.edit))
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Stats grid
            Row(
              children: [
                Expanded(child: _statCard(context, isDark, Icons.mood, 'Avg mood (7d)', avgMood == 0 ? '-' : avgMood.toStringAsFixed(1))),
                const SizedBox(width: 12),
                Expanded(child: _statCard(context, isDark, Icons.flag, 'Goals', totalGoals == 0 ? '0' : '$doneGoals / $totalGoals')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _statCard(context, isDark, Icons.check_circle, 'Self-care today', _selfCareDone.isEmpty ? '0' : _selfCareDone.length.toString())),
                const SizedBox(width: 12),
                Expanded(child: _statCard(context, isDark, Icons.self_improvement, 'Guided sessions', '3')),
              ],
            ),

            const SizedBox(height: 16),

            // Quick tips panel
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
                  Row(
                    children: [
                      Icon(Icons.tips_and_updates, color: isDark ? DarkModeColors.accent : LightModeColors.accent),
                      const SizedBox(width: 8),
                      Text('Quick actions', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _pillButton(context, Icons.mood, 'Add today\'s mood', () => Navigator.pop(context)),
                      _pillButton(context, Icons.flag, 'Add a goal', () => Navigator.pop(context)),
                      _pillButton(context, Icons.spa, 'Open self-care', () => Navigator.pop(context)),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatarCircle(String name, bool isDark) {
    final initials = name.trim().isEmpty
        ? 'Y'
        : name.trim().split(RegExp(r"\s+")).take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [
          isDark ? DarkModeColors.accent.withValues(alpha: 0.9) : LightModeColors.accent.withValues(alpha: 0.9),
          isDark ? DarkModeColors.accent.withValues(alpha: 0.6) : LightModeColors.accent.withValues(alpha: 0.6),
        ]),
      ),
      child: Center(
        child: Text(initials, style: GoogleFonts.inter(color: isDark ? DarkModeColors.onAccent : LightModeColors.onAccent, fontSize: 18, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _statCard(BuildContext context, bool isDark, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 18),
              ),
              const SizedBox(width: 8),
              Text(label, style: GoogleFonts.inter(fontSize: 13, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _pillButton(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? DarkModeColors.surface : LightModeColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 18),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
