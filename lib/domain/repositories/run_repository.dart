import '../models/run_activity.dart';

abstract class RunRepository {
  Future<List<RunActivity>> getAllRuns();
  Future<void> saveRun(RunActivity run);
  Future<RunActivity?> getRunById(String id);
}
