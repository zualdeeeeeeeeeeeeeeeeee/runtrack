import 'dart:convert';
import '../../domain/models/run_activity.dart';
import '../../domain/repositories/run_repository.dart';
import '../datasources/shared_prefs_service.dart';

class RunRepositoryImpl implements RunRepository {
  final SharedPrefsService _prefsService;
  static const String _runsKey = 'run_activities';

  RunRepositoryImpl(this._prefsService);

  @override
  Future<List<RunActivity>> getAllRuns() async {
    final runsJsonStr = _prefsService.getString(_runsKey);
    if (runsJsonStr != null) {
      final List<dynamic> runsJson = jsonDecode(runsJsonStr);
      return runsJson.map((json) => RunActivity.fromJson(json)).toList()
        ..sort((a, b) => b.date.compareTo(a.date)); // Sort by newest first
    }
    return [];
  }

  @override
  Future<void> saveRun(RunActivity run) async {
    final runs = await getAllRuns();
    runs.insert(0, run);
    
    final runsJsonStr = jsonEncode(runs.map((r) => r.toJson()).toList());
    await _prefsService.setString(_runsKey, runsJsonStr);
  }

  @override
  Future<RunActivity?> getRunById(String id) async {
    final runs = await getAllRuns();
    try {
      return runs.firstWhere((run) => run.id == id);
    } catch (e) {
      return null;
    }
  }
}
