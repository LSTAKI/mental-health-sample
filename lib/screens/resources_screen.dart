import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/theme.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = [
      _Res(
        title: 'Find a therapist – Psychology Today',
        desc: 'Search for licensed therapists in your area.',
        url: 'https://www.psychologytoday.com/us/therapists',
      ),
      _Res(
        title: 'Mindfulness basics – Headspace',
        desc: 'Learn mindfulness and guided meditations.',
        url: 'https://www.headspace.com/mindfulness',
      ),
      _Res(
        title: 'Crisis resources – WHO',
        desc: 'Global mental health resources and guidance.',
        url: 'https://www.who.int/campaigns/world-mental-health-day',
      ),
      _Res(
        title: 'If you are in crisis',
        desc: 'In the US, call or text 988. In the EU/UK, call 112/999. Contact local emergency services if you feel at risk.',
        url: 'https://www.opencounseling.com/suicide-hotlines',
      ),
    ];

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
                  child: Icon(Icons.health_and_safety, color: isDark ? DarkModeColors.accent : LightModeColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Text('Resources', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            ...items.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? DarkModeColors.surfaceCard : LightModeColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.launch, color: isDark ? DarkModeColors.accent : LightModeColors.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(r.desc, style: GoogleFonts.inter(fontSize: 13, color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _open(r.url),
                        child: const Text('Open'),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _Res {
  final String title;
  final String desc;
  final String url;
  const _Res({required this.title, required this.desc, required this.url});
}
