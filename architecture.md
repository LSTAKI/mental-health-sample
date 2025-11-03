# Mental Wellness Chatbot - Architecture

## Overview
A sleek, modern mental wellness chatbot website with sophisticated UI design, avoiding Material Design patterns.

## Design Approach
**Sophisticated Monochrome with Calming Accents**
- Light Mode: Pure white backgrounds with soft lavender-grey tones for cards
- Dark Mode: Deep navy-charcoal base with purple-grey elevations
- Accent: Calming purple/lavender for therapeutic feel
- Completely flat design with generous spacing and elegant typography

## Features
1. **Chat Interface**
   - Modern chat bubbles with subtle outlines
   - User messages aligned right (purple accent)
   - Bot messages aligned left (grey tones)
   - Typing indicator animation
   - Smooth message animations

2. **Welcome Screen**
   - Clean introduction to the mental wellness bot
   - Quick start prompts/suggestions
   - Elegant minimalist design

3. **Local Storage**
   - Save conversation history
   - Persist user preferences

## Data Models
### Message Model (lib/models/message.dart)
- id: String
- content: String
- isUser: bool
- timestamp: DateTime
- createdAt: DateTime
- updatedAt: DateTime

### Conversation Model (lib/models/conversation.dart)
- id: String
- messages: List<Message>
- createdAt: DateTime
- updatedAt: DateTime

## Services
### ChatService (lib/services/chat_service.dart)
- Generate bot responses based on user input
- Mental wellness conversation logic
- Save/load conversation history using shared_preferences

## Widget Structure
### Screens
- **ChatScreen** (lib/screens/chat_screen.dart): Main chat interface

### Components
- **MessageBubble** (lib/widgets/message_bubble.dart): Individual chat message
- **ChatInput** (lib/widgets/chat_input.dart): Input field with send button
- **TypingIndicator** (lib/widgets/typing_indicator.dart): Animated typing dots
- **WelcomeCard** (lib/widgets/welcome_card.dart): Initial welcome message

## Implementation Steps
1. Update theme with sophisticated monochrome color palette
2. Create data models (Message, Conversation)
3. Implement ChatService with local storage
4. Build reusable chat components
5. Create ChatScreen with modern UI
6. Add sample mental wellness conversation patterns
7. Test and debug with compile_project
