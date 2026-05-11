import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';

class VoiceService {
  static final _player = AudioPlayer();
  static const _apiKey = 'sk_4c9a32feb4671ea57eab082a8b3d164c3d91dd708971fe0f';
  static const _voiceId = 'kqVT88a5QfII1HNAEPTJ';

  static Future<void> speak(String text) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.elevenlabs.io/v1/text-to-speech/$_voiceId'),
        headers: {
          'Accept': 'audio/mpeg',
          'Content-Type': 'application/json',
          'xi-api-key': _apiKey,
        },
        body: jsonEncode({
          'text': text,
          'model_id': 'eleven_monolingual_v1',
          'voice_settings': {
            'stability': 0.4,
            'similarity_boost': 0.8,
          }
        }),
      );

      if (response.statusCode == 200) {
        final audioBytes = response.bodyBytes;

        // Save to temp file
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/tts_audio.mp3');
        await tempFile.writeAsBytes(audioBytes);

        // Play audio
        await _player.play(DeviceFileSource(tempFile.path));
      } else {
        print('ElevenLabs error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('VoiceService error: $e');
    }
  }
}

