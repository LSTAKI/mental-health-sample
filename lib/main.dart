import 'package:flutter/material.dart';
import 'package:safekeep/theme.dart';
import 'package:safekeep/screens/home_screen.dart';
import 'package:safekeep/services/wellness_storage.dart';
import 'package:safekeep/screens/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Seed local sample data for showcasing features (excludes chat)
  await WellnessStorage().ensureSeeded();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeKeep - Mental Wellness',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
      routes: {
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}
