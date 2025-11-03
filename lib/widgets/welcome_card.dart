import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/theme.dart';

class WelcomeCard extends StatelessWidget {
  final void Function(String) onSuggestionTap;

  const WelcomeCard({super.key, required this.onSuggestionTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.psychology_outlined,
                size: 40,
                color: isDark ? DarkModeColors.accent : LightModeColors.accent,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Welcome to SafeKeep',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: isDark ? DarkModeColors.onSurface : LightModeColors.onSurface,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your mental wellness companion',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Text(
              'How are you feeling today?',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? DarkModeColors.onSurface : LightModeColors.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                _SuggestionChip(
                  label: "I'm feeling anxious",
                  onTap: () => onSuggestionTap("I'm feeling anxious"),
                  isDark: isDark,
                ),
                _SuggestionChip(
                  label: "I'm stressed",
                  onTap: () => onSuggestionTap("I'm stressed"),
                  isDark: isDark,
                ),
                _SuggestionChip(
                  label: "I need someone to talk to",
                  onTap: () => onSuggestionTap("I need someone to talk to"),
                  isDark: isDark,
                ),
                _SuggestionChip(
                  label: "I'm feeling grateful",
                  onTap: () => onSuggestionTap("I'm feeling grateful"),
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  const _SuggestionChip({
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? DarkModeColors.border : LightModeColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: isDark ? DarkModeColors.onSurface : LightModeColors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
