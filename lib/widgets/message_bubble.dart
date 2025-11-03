import 'package:flutter/material.dart';
import 'package:safekeep/models/message.dart';
import 'package:safekeep/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class MessageBubble extends StatelessWidget {
  final Message message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alignment = message.isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor = message.isUser 
        ? (isDark ? DarkModeColors.userBubble : LightModeColors.userBubble)
        : (isDark ? DarkModeColors.botBubble : LightModeColors.botBubble);
    final textColor = message.isUser 
        ? (isDark ? DarkModeColors.onAccent : LightModeColors.onAccent)
        : (isDark ? DarkModeColors.onSurface : LightModeColors.onSurface);
    final timeColor = message.isUser 
        ? (isDark ? DarkModeColors.onAccent.withValues(alpha: 0.7) : LightModeColors.onAccent.withValues(alpha: 0.7))
        : (isDark ? DarkModeColors.onSurfaceSecondary : LightModeColors.onSurfaceSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Align(
        alignment: alignment,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          builder: (context, value, child) => Transform.scale(
            scale: value,
            alignment: alignment,
            child: Opacity(opacity: value, child: child),
          ),
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(20),
              border: message.isUser 
                  ? null 
                  : Border.all(color: isDark ? DarkModeColors.border : LightModeColors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    height: 1.5,
                    color: textColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _formatTime(message.timestamp),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: timeColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '\$hour:\$minute';
  }
}
