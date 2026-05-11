import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class ConversationService {
  static const _boxName = 'conversations';
  static List<String> _currentSession = [];

  /// Start a new in-memory session
  static void startNewSession() {
    _currentSession = [];
  }

  /// Add a message to the current in-memory session
  static void addMessage(String message) {
    _currentSession.add(message);
  }

  /// Save the current session into Hive storage with a timestamped key
  static Future<void> endAndSaveSession() async {
    final box = await Hive.openBox<List>(_boxName);
    final timestamp = DateFormat('yyyy-MM-dd_HH:mm:ss').format(DateTime.now());
    await box.put(timestamp, List<String>.from(_currentSession));
    _currentSession = [];
  }

  /// Get all saved sessions
  static Future<Map<String, List<String>>> getAllSessions() async {
    final box = await Hive.openBox<List>(_boxName);
    final rawMap = box.toMap();

    // Safely cast each value to List<String>
    return rawMap.map((key, value) {
      final safeList = value?.map((e) => e.toString()).toList() ?? <String>[];
      return MapEntry(key.toString(), safeList);
    });
  }

  /// Get the messages of a specific session
  static Future<List<String>> getSession(String key) async {
    final box = await Hive.openBox<List>(_boxName);
    final messages = box.get(key) ?? [];
    return messages.map((e) => e.toString()).toList();
  }

  /// Delete a specific session
  static Future<void> deleteSession(String key) async {
    final box = await Hive.openBox<List>(_boxName);
    await box.delete(key);
  }

  /// Clear all saved sessions
  static Future<void> clearAllSessions() async {
    final box = await Hive.openBox<List>(_boxName);
    await box.clear();
  }
}

