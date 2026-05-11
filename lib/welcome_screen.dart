// welcome_screen.dart
import 'package:flutter/material.dart';
import '../services/conversation_service.dart';
import '../handlers/llm_voice_handler.dart';
import 'home_screen.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:async';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final List<Map<String, String>> _questions = [
    {"q": "What’s your name?"},
    {"q": "Do you live alone or with others?"},
    {"q": "How have you been feeling lately?"},
    {"q": "Do you ever find it hard to focus or remember things?"},
    {"q": "Are you currently receiving any treatment or care?"},
    {"q": "Is there anything you'd like me to help you with regularly?"},
    {"q": "Do you sometimes feel confused about where you are or what time it is?"},
    {"q": "Has anyone close to you noticed any changes in your behavior?"},
    {"q": "Do you feel comfortable managing your daily tasks on your own?"}
  ];

  final List<String> _answers = [];
  int _current = 0;
  bool _isListening = false;
  bool _showMicPulse = false;
  late stt.SpeechToText _speech;
  Timer? _silenceTimer;
  String _transcript = '';

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();

    Future.delayed(const Duration(milliseconds: 400), () async {
      await LLMVoiceHandler.speak("Welcome! I'm Mira, your companion. Let's have a short chat.");
      _askCurrentQuestion();
    });
  }

  Future<void> _askCurrentQuestion() async {
    await LLMVoiceHandler.speak(_questions[_current]['q']!);
    _toggleListening();
  }

  void _toggleListening() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() {
          _isListening = true;
          _showMicPulse = true;
        });

        _speech.listen(
          onResult: (val) {
            _transcript = val.recognizedWords;
            _restartSilenceTimer();
            if (val.finalResult) {
              _saveAnswer(_transcript);
            }
          },
          pauseFor: const Duration(seconds: 1),
        );
      }
    } else {
      _speech.stop();
      setState(() {
        _isListening = false;
        _showMicPulse = false;
      });
    }
  }

  void _restartSilenceTimer() {
    _silenceTimer?.cancel();
    _silenceTimer = Timer(const Duration(seconds: 2), () {
      if (_transcript.trim().isEmpty) {
        LLMVoiceHandler.speak("I didn't catch that. Could you try again?");
      } else {
        _saveAnswer(_transcript);
      }
    });
  }

  void _saveAnswer(String response) async {
    _speech.stop();
    _silenceTimer?.cancel();
    setState(() {
      _isListening = false;
      _showMicPulse = false;
    });

    final processed = await LLMVoiceHandler.askAndRespond(_questions[_current]['q']!, response);
    _answers.add("${_questions[_current]['q']} → $processed");

    if (_current + 1 < _questions.length) {
      setState(() => _current++);
      _askCurrentQuestion();
    } else {
      _completeIntro();
    }
  }

  void _skip() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _completeIntro() {
    ConversationService.startNewSession();
    for (final entry in _answers) {
      ConversationService.addMessage(entry);
    }
    ConversationService.endAndSaveSession();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onTap: _toggleListening,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        height: 100,
        width: 100,
        decoration: BoxDecoration(
          color: _isListening ? Colors.red : Colors.grey[400],
          shape: BoxShape.circle,
          boxShadow: _showMicPulse
              ? [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.6),
                    spreadRadius: 4,
                    blurRadius: 20,
                  )
                ]
              : [],
        ),
        child: const Icon(Icons.mic, size: 50, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_current]['q']!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        actions: [
          TextButton(
            onPressed: _skip,
            child: const Text('Skip', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(question, style: const TextStyle(fontSize: 20), textAlign: TextAlign.center),
            const SizedBox(height: 40),
            _buildMicButton(),
            const SizedBox(height: 20),
            if (_isListening) const Text("Listening...", style: TextStyle(color: Colors.red))
          ],
        ),
      ),
    );
  }
}

