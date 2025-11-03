import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safekeep/models/mood_entry.dart';
import 'package:safekeep/models/goal.dart';
import 'package:safekeep/models/profile.dart';

class WellnessStorage {
  static const String _moodKey = 'mood_entries';
  static const String _goalsKey = 'goals';
  static const String _profileKey = 'profile';
  static const String _seededKey = 'seeded_v1';

  // Mood entries
  Future<List<MoodEntry>> loadMoodEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_moodKey);
    if (jsonStr == null) return [];
    try {
      final data = json.decode(jsonStr);
      if (data is List) {
        final entries = <MoodEntry>[];
        for (final e in data) {
          try {
            entries.add(MoodEntry.fromJson(e as Map<String, dynamic>));
          } catch (_) {
            // skip corrupted
          }
        }
        // sanitize back
        await _saveMoodEntries(entries);
        return entries;
      }
    } catch (_) {}
    // if corrupted, reset
    await _saveMoodEntries([]);
    return [];
  }

  Future<void> addOrUpdateMoodEntry(MoodEntry entry) async {
    final entries = await loadMoodEntries();
    final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
    final filtered = entries.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return d != day;
    }).toList();
    filtered.add(entry);
    filtered.sort((a, b) => a.date.compareTo(b.date));
    await _saveMoodEntries(filtered);
  }

  Future<void> _saveMoodEntries(List<MoodEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_moodKey, json.encode(entries.map((e) => e.toJson()).toList()));
  }

  // Goals
  Future<List<Goal>> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_goalsKey);
    if (jsonStr == null) return [];
    try {
      final data = json.decode(jsonStr);
      if (data is List) {
        final items = <Goal>[];
        for (final g in data) {
          try {
            items.add(Goal.fromJson(g as Map<String, dynamic>));
          } catch (_) {
            // skip invalid
          }
        }
        await _saveGoals(items);
        return items;
      }
    } catch (_) {}
    await _saveGoals([]);
    return [];
  }

  Future<void> upsertGoal(Goal goal) async {
    final goals = await loadGoals();
    final idx = goals.indexWhere((g) => g.id == goal.id);
    if (idx >= 0) {
      goals[idx] = goal;
    } else {
      goals.add(goal);
    }
    await _saveGoals(goals);
  }

  Future<void> deleteGoal(String id) async {
    final goals = await loadGoals();
    goals.removeWhere((g) => g.id == id);
    await _saveGoals(goals);
  }

  Future<void> _saveGoals(List<Goal> goals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalsKey, json.encode(goals.map((g) => g.toJson()).toList()));
  }

  // Self-care checklist per day: store list of done ids
  String _selfCareKey(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final s = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return 'selfcare_done_' + s;
  }

  Future<Set<String>> loadSelfCareDone(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_selfCareKey(date));
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveSelfCareDone(DateTime date, Set<String> done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_selfCareKey(date), done.toList());
  }

  // Profile
  Future<Profile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_profileKey);
    if (jsonStr == null) {
      return const Profile(name: 'You');
    }
    try {
      final data = json.decode(jsonStr);
      if (data is Map<String, dynamic>) {
        return Profile.fromJson(data);
      }
    } catch (_) {}
    return const Profile(name: 'You');
  }

  Future<void> saveProfile(Profile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, json.encode(profile.toJson()));
  }

  // One-time sample data seeding (excluding chat)
  Future<void> ensureSeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final seeded = prefs.getBool(_seededKey) ?? false;
    if (seeded) return;

    // Seed profile
    const sampleProfile = Profile(
      name: 'Alex Rivera',
      pronouns: 'they/them',
      bio: 'Working on consistency • Mindfulness, daily walks, and better sleep',
    );
    await saveProfile(sampleProfile);

    // Seed last 7 days mood (1..5) with a gentle curve
    final now = DateTime.now();
    final moods = <MoodEntry>[];
    final baseline = 3;
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final delta = [-1, 0, 1, 1, 0, 1, -0][6 - i]; // hand-tuned week pattern
      final mood = (baseline + delta).clamp(1, 5);
      final note = switch (i) {
        6 => 'Felt a bit off — slow start',
        5 => 'Short walk helped clear my head',
        4 => 'Productive day at work',
        3 => 'Great focus session and hydration',
        2 => 'Energy dipped, took breaks',
        1 => 'Nice chat with a friend',
        _ => 'Relaxed evening, light reading',
      };
      moods.add(MoodEntry(date: day, mood: mood as int, note: note));
    }
    await _saveMoodEntries(moods);

    // Seed goals
    final nowTs = DateTime.now();
    final seededGoals = <Goal>[
      Goal(
        id: 'g1',
        title: 'Walk 20 minutes daily',
        description: 'Build a steady movement routine',
        targetDate: nowTs.add(const Duration(days: 14)),
        completed: false,
        createdAt: nowTs.subtract(const Duration(days: 10)),
        updatedAt: nowTs.subtract(const Duration(days: 1)),
      ),
      Goal(
        id: 'g2',
        title: 'Journal 3x this week',
        description: 'Quick reflections for clarity',
        targetDate: nowTs.add(const Duration(days: 5)),
        completed: true,
        createdAt: nowTs.subtract(const Duration(days: 6)),
        updatedAt: nowTs.subtract(const Duration(days: 2)),
      ),
      Goal(
        id: 'g3',
        title: 'Sleep before 11pm (5 days)',
        description: 'Stabilize sleep schedule',
        targetDate: nowTs.add(const Duration(days: 10)),
        completed: false,
        createdAt: nowTs.subtract(const Duration(days: 3)),
        updatedAt: nowTs,
      ),
    ];
    await _saveGoals(seededGoals);

    // Seed self-care done today (some items)
    final today = DateTime(nowTs.year, nowTs.month, nowTs.day);
    await saveSelfCareDone(today, {'water', 'stretch'});

    await prefs.setBool(_seededKey, true);
  }
}
