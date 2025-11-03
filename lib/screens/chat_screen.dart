import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:safekeep/models/message.dart';
import 'package:safekeep/services/chat_service.dart';
import 'package:safekeep/theme.dart';
import 'package:safekeep/widgets/message_bubble.dart';
import 'package:safekeep/widgets/typing_indicator.dart';
import 'package:safekeep/widgets/chat_input.dart';
import 'package:safekeep/widgets/welcome_card.dart';

class ChatScreen extends StatefulWidget {
  final bool showAppBar;

  const ChatScreen({super.key, this.showAppBar = true});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConversation();
  }

  Future<void> _loadConversation() async {
    await _chatService.loadConversation();
    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _handleSend() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isTyping) return;

    _textController.clear();
    await _chatService.addMessage(text, true);
    setState(() => _isTyping = true);
    _scrollToBottom();

    final response = await _chatService.generateBotResponse(text);
    await _chatService.addMessage(response, false);
    setState(() => _isTyping = false);
    _scrollToBottom();
  }

  Future<void> _handleSuggestion(String suggestion) async {
    _textController.text = suggestion;
    await _handleSend();
  }

  Future<void> _clearChat() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Conversation', style: GoogleFonts.inter()),
        content: Text('Are you sure you want to clear this conversation?', style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Clear', style: GoogleFonts.inter(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _chatService.clearConversation();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (isDark ? DarkModeColors.accent : LightModeColors.accent).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.psychology_outlined,
                      size: 20,
                      color: isDark ? DarkModeColors.accent : LightModeColors.accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'SafeKeep',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              actions: [
                if (_chatService.messages.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _clearChat,
                    tooltip: 'Clear conversation',
                  ),
              ],
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: _chatService.messages.isEmpty
                ? WelcomeCard(onSuggestionTap: _handleSuggestion)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: _chatService.messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isTyping && index == _chatService.messages.length) {
                        return const TypingIndicator();
                      }
                      return MessageBubble(message: _chatService.messages[index]);
                    },
                  ),
          ),
          ChatInput(
            controller: _textController,
            onSend: _handleSend,
            isEnabled: !_isTyping,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
