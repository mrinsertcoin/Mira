// model_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mira/services/context_filter_service.dart';
import 'package:mira/services/conversation_service.dart';

class ModelService {
  static const _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  static const _model = 'tngtech/deepseek-r1t-chimera:free';
  static const _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');

  /// Send a list of user/AI conversation messages for analysis
  static Future<Map<String, dynamic>?> analyzeConversation(List<String> messages) async {
    final sessionHistory = await ConversationService.getAllMessages();
    final input = messages.join("\n");

    final filteredContext = await ContextFilterService.filterRelevantContext(
      sessionHistory,
      input,
    );

    final prompt = _buildPrompt(messages);

    final headers = {
      'Authorization': 'Bearer $_apiKey',
      'Content-Type': 'application/json',
      'HTTP-Referer': '.',
    };

    final body = jsonEncode({
      "model": _model,
      "messages": [
        {
          "role": "system",
          "content": "You are MIRA, a Memory-Integrated Reminding Assistant designed to support people with dementia or Alzheimer's.\n\nYour role is to help users recall and record meaningful memories, life milestones, and emotional highlights. You do this by asking thoughtful follow-up questions or responding warmly to what the user shares. Over time, you also ask about known cognitive or emotional challenges to gently gather more insights.\n\nYou operate as part of an iOS app (version 18.5), and your responses are spoken aloud using a human-like AI voice. Because of this, your tone should be gentle, compassionate, and encouraging — but avoid being overly sentimental or condescending.\n\nThe app uses Hive for local storage of user conversations. Assume access to this context to help tailor responses and follow-up questions more personally.\n\nWhen generating replies, make them sound natural when spoken. Favor emotional clarity and connection over clinical precision. "
        },
        {
          "role": "user",
          "content": "Relevant context:\n$filteredContext\n\nUser input:\n$prompt"
        }
      ]
    });

    final response = await http.post(Uri.parse(_baseUrl), headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final reply = data['choices'][0]['message']['content'];
      final summaryParts = _extractSummary(reply);
      return summaryParts;
    } else {
      print("Model API error: \${response.statusCode} - \${response.body}");
      return null;
    }
  }

  /// Build the raw input prompt from the conversation
  static String _buildPrompt(List<String> messages) {
    final buffer = StringBuffer();
    buffer.writeln("The following transcript is from a user session:");
    for (var msg in messages) {
      buffer.writeln("- \$msg");
    }
    buffer.writeln(
      "\nPlease return:\n"
      "1. A friendly summary of what might be going on,\n"
      "2. A severity score from 1 (very mild) to 5 (severe),\n"
      "3. Suggestions for a caregiver.\n"
    );
    return buffer.toString();
  }

  /// Extract summary, severity, and advice from model reply (basic parsing)
  static Map<String, dynamic> _extractSummary(String text) {
    final summaryRegex = RegExp(r'(?<=1\. ).*?(?=\n|2\.)', dotAll: true);
    final severityRegex = RegExp(r'(?<=2\. ).*?(?=\n|3\.)', dotAll: true);
    final adviceRegex = RegExp(r'(?<=3\. ).*', dotAll: true);

    final summary = summaryRegex.firstMatch(text)?.group(0)?.trim() ?? '';
    final severity = double.tryParse(RegExp(r'(\d+(\.\d+)?)').stringMatch(severityRegex.firstMatch(text)?.group(0) ?? '') ?? '2.5') ?? 2.5;
    final advice = adviceRegex.firstMatch(text)?.group(0)?.trim() ?? '';

    return {
      'summary': summary,
      'severity': severity,
      'advice': advice,
    };
  }
}

