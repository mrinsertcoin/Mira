// report_service.dart
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class ReportService {
  static const _boxName = 'weekly_reports';

  /// Save a report for a specific week
  static Future<void> saveWeeklyReport({
    required String summary,
    required double severity,
    required String advice,
  }) async {
    final box = await Hive.openBox<Map>(_boxName);
    final now = DateTime.now();
    final weekKey = _getWeekKey(now);

    final report = {
      'summary': summary,
      'severity': severity,
      'advice': advice,
      'timestamp': now.toIso8601String(),
    };

    await box.put(weekKey, report);
  }

  /// Fetch all saved weekly reports
  static Future<Map<String, Map>> getAllReports() async {
    final box = await Hive.openBox<Map>(_boxName);
    return Map<String, Map>.from(box.toMap());
  }

  /// Fetch report for a specific week (e.g., 2025-W25)
  static Future<Map?> getReport(String weekKey) async {
    final box = await Hive.openBox<Map>(_boxName);
    return box.get(weekKey);
  }

  /// Delete all reports
  static Future<void> clearReports() async {
    final box = await Hive.openBox<Map>(_boxName);
    await box.clear();
  }

  /// Format week key like "2025-W24"
  static String _getWeekKey(DateTime date) {
    final weekOfYear = int.parse(DateFormat('w').format(date));
    final year = date.year;
    return '$year-W$weekOfYear';
  }
}
