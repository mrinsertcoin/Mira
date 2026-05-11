
// llm_voice_handler.dart
import '../services/model_service.dart';
import '../services/voice_service.dart';

class LLMVoiceHandler {
  static Future<void> handleUserInput(String input, {String? context}) async {
    try {
      final prompt = context != null ? "$context\nUser: $input" : input;
      final llmResponse = await ModelService.queryLLM(prompt);

      if (llmResponse != null && llmResponse.isNotEmpty) {
        await VoiceService.speak(llmResponse);
      } else {
        await VoiceService.speak("I'm not sure how to respond to that.");
      }
    } catch (e) {
      print("LLMVoiceHandler error: $e");
      await VoiceService.speak("There was a problem understanding you.");
    }
  }
}
