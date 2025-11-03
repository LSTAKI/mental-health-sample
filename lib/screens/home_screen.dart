import 'package:flutter/material.dart';
import 'package:safekeep/screens/chat_screen.dart';
import 'package:safekeep/screens/mood_tracker_screen.dart';
import 'package:safekeep/screens/relief_screen.dart';
import 'package:safekeep/screens/meditation_screen.dart';
import 'package:safekeep/screens/goals_screen.dart';
import 'package:safekeep/screens/resources_screen.dart';
import 'package:safekeep/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pages = [
      const ChatScreen(showAppBar: false),
      const MoodTrackerScreen(),
      const ReliefScreen(),
      const MeditationScreen(),
      const GoalsScreen(),
      const ResourcesScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            IndexedStack(index: _index, children: pages),
            // Top-right profile button overlay
            Positioned(
              right: 12,
              top: 8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).pushNamed('/profile'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 18, color: isDark ? DarkModeColors.accent : LightModeColors.accent),
                        const SizedBox(width: 6),
                        Text('Profile', style: Theme.of(context).textTheme.labelMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: isDark ? DarkModeColors.surface : LightModeColors.surface,
        surfaceTintColor: Colors.transparent,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.mood_outlined), selectedIcon: Icon(Icons.mood), label: 'Mood'),
          NavigationDestination(icon: Icon(Icons.spa_outlined), selectedIcon: Icon(Icons.spa), label: 'Relief'),
          NavigationDestination(icon: Icon(Icons.self_improvement_outlined), selectedIcon: Icon(Icons.self_improvement), label: 'Meditate'),
          NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag), label: 'Goals'),
          NavigationDestination(icon: Icon(Icons.health_and_safety_outlined), selectedIcon: Icon(Icons.health_and_safety), label: 'Resources'),
        ],
        onDestinationSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
