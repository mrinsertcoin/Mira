// active_conversation_screen.dart
import 'package:flutter/material.dart';
import '../services/model_service.dart';
import '../services/voice_service.dart';
import '../services/conversation_service.dart';

class ActiveConversationScreen extends StatefulWidget {
  const ActiveConversationScreen({super.key});

  @override
  State<ActiveConversationScreen> createState() => _ActiveConversationScreenState();
}

class _ActiveConversationScreenState extends State<ActiveConversationScreen> {
  final List<String> messages = [];
  final TextEditingController controller = TextEditingController();
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    ConversationService.startNewSession();
  }

  void handleSend() async {
    final text = controller.text.trim();
    if (text.isEmpty || isProcessing) return;

    setState(() {
      messages.add("You: $text");
      isProcessing = true;
    });
    ConversationService.addMessage("You: $text");
    controller.clear();

    final aiReply = await ModelService.analyzeConversation(messages);
    final replyText = aiReply?['summary'] ?? "I'm here with you.";

    setState(() {
      messages.add("Mira: $replyText");
      isProcessing = false;
    });

    ConversationService.addMessage("Mira: $replyText");
    VoiceService.speak(replyText);
  }

  @override
  void dispose() {
    ConversationService.endAndSaveSession();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active Conversation')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Text(messages[index]),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: !isProcessing,
                    decoration: const InputDecoration(
                      hintText: 'Say something to Mira...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => handleSend(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: isProcessing ? null : handleSend,
                  child: const Text("Send"),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
