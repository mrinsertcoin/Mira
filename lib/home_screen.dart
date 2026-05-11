// home_screen.dart
import 'package:flutter/material.dart';
import 'active_conversation_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';
import '../services/report_service.dart';
import '../services/model_service.dart';
import '../services/conversation_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _runDemoReport(BuildContext context) async {
    final fakeMessages = [
      "I sometimes forget where I put things.",
      "My daughter says I repeat stories often.",
      "I don’t always remember appointments.",
    ];

    final result = await ModelService.analyzeConversation(fakeMessages);

    if (result != null) {
      await ReportService.saveWeeklyReport(
        summary: result['summary'],
        severity: result['severity'],
        advice: result['advice'],
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo report saved')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mira'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Welcome to Mira. How would you like to continue?",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ActiveConversationScreen()),
                );
              },
              child: const Text("Start Active Conversation"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // TODO: Replace with actual PassiveConversationScreen
              },
              child: const Text("Start Passive Listening"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportScreen()),
                );
              },
              child: const Text("View Reports"),
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => _runDemoReport(context),
              child: const Text("🧪 Run Demo Report", style: TextStyle(color: Colors.grey)),
            )
          ],
        ),
      ),
    );
  }
}
