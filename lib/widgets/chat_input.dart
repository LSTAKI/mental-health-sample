import 'package:flutter/material.dart';
import 'package:safekeep/theme.dart';

class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isEnabled;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? DarkModeColors.surface : LightModeColors.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? DarkModeColors.border : LightModeColors.border,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: isEnabled,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Share your thoughts...',
                  hintStyle: TextStyle(
                    color: isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary,
                  ),
                ),
                onSubmitted: isEnabled ? (_) => onSend() : null,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: isEnabled 
                    ? (isDark ? DarkModeColors.accent : LightModeColors.accent)
                    : (isDark ? DarkModeColors.border : LightModeColors.border),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: isEnabled ? onSend : null,
                icon: Icon(
                  Icons.arrow_upward,
                  color: isDark ? DarkModeColors.onAccent : LightModeColors.onAccent,
                ),
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
