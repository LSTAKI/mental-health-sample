import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safekeep/models/message.dart';
import 'package:safekeep/models/conversation.dart';

class ChatService {
  static const String _conversationKey = 'current_conversation';
  List<Message> _messages = [];

  List<Message> get messages => List.unmodifiable(_messages);

  Future<void> loadConversation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversationJson = prefs.getString(_conversationKey);
      if (conversationJson != null) {
        final data = json.decode(conversationJson);
        final conversation = Conversation.fromJson(data);
        _messages = conversation.messages;
      }
    } catch (e) {
      _messages = [];
      await _saveConversation();
    }
  }

  Future<void> _saveConversation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final conversation = Conversation(
        id: 'main',
        messages: _messages,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final cleanMessages = _messages.where((m) => m.content.isNotEmpty).toList();
      final cleanConversation = conversation.copyWith(messages: cleanMessages);
      await prefs.setString(_conversationKey, json.encode(cleanConversation.toJson()));
    } catch (e) {
      print('Error saving conversation: \$e');
    }
  }

  Future<void> addMessage(String content, bool isUser) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      isUser: isUser,
      timestamp: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _messages.add(message);
    await _saveConversation();
  }

  Future<String> generateBotResponse(String userMessage) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    final lowerMessage = userMessage.toLowerCase();
    
    final responses = <String, List<String>>{
      'anxious': [
        "I hear that you're feeling anxious. It's completely normal to feel this way. Take a deep breath with me - in for 4, hold for 4, out for 4. What specific thoughts are making you anxious right now?",
        "Anxiety can feel overwhelming, but you're taking a brave step by talking about it. Have you tried grounding yourself in the present moment? Try naming 5 things you can see around you.",
        "Thank you for sharing that you're feeling anxious. Remember, feelings are temporary. What usually helps you feel calmer?",
      ],
      'stress': [
        "Stress is your body's way of responding to demands. Let's work through this together. What's the main source of your stress right now?",
        "I understand stress can be exhausting. Have you been taking breaks today? Even 5 minutes of stepping away can help reset your mind.",
        "Stress affects us all. It's important to acknowledge it rather than push it away. What would make today feel a little lighter for you?",
      ],
      'sad': [
        "I'm sorry you're feeling sad. Your feelings are valid, and it's okay to not be okay sometimes. Would you like to talk about what's making you feel this way?",
        "Sadness is a natural emotion, and it's important to acknowledge it. You don't have to go through this alone. What brings you comfort when you're feeling down?",
        "Thank you for being honest about how you're feeling. Sometimes sitting with sadness is part of healing. Is there something specific on your mind?",
      ],
      'happy': [
        "That's wonderful to hear! It's great that you're experiencing happiness. What's bringing you joy today?",
        "I'm so glad you're feeling happy! These positive moments are worth celebrating. What made today special?",
        "Your happiness is beautiful! Holding onto these good feelings can help during harder times. What's contributing to your good mood?",
      ],
      'sleep': [
        "Sleep is so important for mental wellness. Are you having trouble falling asleep or staying asleep? Let's explore some strategies that might help.",
        "Quality sleep can really impact how we feel. Have you tried establishing a bedtime routine? Reducing screen time an hour before bed can make a big difference.",
        "Sleep difficulties are common, especially during stressful times. What does your evening routine look like?",
      ],
      'overwhelmed': [
        "Feeling overwhelmed is a sign that you're juggling a lot. Let's break things down into smaller, manageable pieces. What's the most pressing thing right now?",
        "When everything feels like too much, it helps to focus on just one thing at a time. What's one small step you could take today?",
        "Being overwhelmed can make everything seem impossible. Remember, you don't have to do everything at once. What can wait until tomorrow?",
      ],
      'lonely': [
        "Loneliness can be really painful. Know that reaching out, even here, is a step toward connection. What would help you feel less alone right now?",
        "Feeling lonely is more common than you might think. You're not alone in feeling alone, if that makes sense. Is there someone you could reach out to?",
        "I hear that you're feeling lonely. Connection is a fundamental human need. What are some ways you usually connect with others?",
      ],
      'grateful': [
        "Gratitude is such a powerful practice. It's lovely that you're taking time to acknowledge the good. What are you feeling grateful for?",
        "That's a beautiful mindset. Focusing on gratitude can really shift our perspective. Would you like to share what you're thankful for?",
        "Gratitude helps us notice the positive even during difficult times. What's bringing you this sense of thankfulness?",
      ],
      'help': [
        "I'm here to support you on your mental wellness journey. You can talk to me about how you're feeling, and I'll do my best to provide guidance and encouragement.",
        "I can help you explore your feelings, suggest coping strategies, and provide a safe space to express yourself. What would be most helpful for you right now?",
        "I'm here to listen and support you. Whether you're dealing with stress, anxiety, sadness, or just need someone to talk to, I'm here for you.",
      ],
    };

    for (final key in responses.keys) {
      if (lowerMessage.contains(key)) {
        final options = responses[key]!;
        return options[Random().nextInt(options.length)];
      }
    }

    final defaultResponses = [
      "Thank you for sharing that with me. How are you feeling about it?",
      "I'm listening. Tell me more about what's on your mind.",
      "That sounds important. How is this affecting you right now?",
      "I appreciate you opening up. What would help you feel better about this situation?",
      "It takes courage to express your thoughts. What do you need most right now?",
      "I hear you. How long have you been feeling this way?",
      "Your feelings matter. What's been the hardest part for you?",
      "Thank you for trusting me with this. How can I best support you?",
      "That's a lot to carry. What would make things feel more manageable?",
      "I'm here for you. What else would you like to talk about?",
    ];

    return defaultResponses[Random().nextInt(defaultResponses.length)];
  }

  Future<void> clearConversation() async {
    _messages = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_conversationKey);
  }
}
