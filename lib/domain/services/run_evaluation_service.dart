import '../models/run_activity.dart';
import '../models/stats_and_badge.dart';
import '../models/personal_best.dart';
import '../repositories/profile_repository.dart';

class RunEvaluationResult {
  final List<Badge> newBadges;
  final bool newPb1k;
  final bool newPb3k;
  final bool newPb5k;
  final bool newPb10k;

  RunEvaluationResult({
    required this.newBadges,
    required this.newPb1k,
    required this.newPb3k,
    required this.newPb5k,
    required this.newPb10k,
  });

  bool get hasAnyNewRecord => newBadges.isNotEmpty || newPb1k || newPb3k || newPb5k || newPb10k;
}

class RunEvaluationService {
  final ProfileRepository _profileRepository;

  RunEvaluationService(this._profileRepository);

  Future<RunEvaluationResult> evaluateRun(RunActivity run) async {
    // 1. Update User Stats
    final stats = await _profileRepository.getUserStats();
    final newDistance = stats.totalDistanceKm + run.distanceKm;
    final newActivities = stats.totalActivities + 1;
    final newCalories = stats.totalCalories + run.calories;
    
    // Streak logic (simplified for local demo)
    final newStreak = stats.currentStreakDays + 1; 

    final newStats = UserStats(
      totalDistanceKm: newDistance,
      totalActivities: newActivities,
      totalCalories: newCalories,
      currentStreakDays: newStreak,
    );
    await _profileRepository.updateUserStats(newStats);

    // 2. Evaluate Badges
    final badges = await _profileRepository.getBadges();
    List<Badge> newEarnedBadges = [];
    
    for (int i = 0; i < badges.length; i++) {
      if (!badges[i].isEarned) {
        bool earned = false;
        switch (badges[i].id) {
          case 'first_run':
            earned = newActivities >= 1;
            break;
          case '5km':
            earned = run.distanceKm >= 5.0;
            break;
          case '50km_total':
            earned = newDistance >= 50.0;
            break;
          case '100km_total':
            earned = newDistance >= 100.0;
            break;
          case 'streak_7':
            earned = newStreak >= 7;
            break;
        }

        if (earned) {
          badges[i] = badges[i].copyWith(isEarned: true, earnedDate: DateTime.now());
          newEarnedBadges.add(badges[i]);
        }
      }
    }

    // 3. Evaluate Personal Best
    final currentPb = await _profileRepository.getPersonalBests();
    int pace = run.paceSecondsPerKm;
    double dist = run.distanceKm;
    
    bool newPb1k = false;
    bool newPb3k = false;
    bool newPb5k = false;
    bool newPb10k = false;

    int new1k = currentPb.paceSecondsPerKm1k;
    int new3k = currentPb.paceSecondsPerKm3k;
    int new5k = currentPb.paceSecondsPerKm5k;
    int new10k = currentPb.paceSecondsPerKm10k;

    if (dist >= 1.0) {
      if (new1k == 0 || pace < new1k) { new1k = pace; newPb1k = true; }
    }
    if (dist >= 3.0) {
      if (new3k == 0 || pace < new3k) { new3k = pace; newPb3k = true; }
    }
    if (dist >= 5.0) {
      if (new5k == 0 || pace < new5k) { new5k = pace; newPb5k = true; }
    }
    if (dist >= 10.0) {
      if (new10k == 0 || pace < new10k) { new10k = pace; newPb10k = true; }
    }
    
    if (newPb1k || newPb3k || newPb5k || newPb10k) {
      // Check PB Badge
      final pbBadgeIndex = badges.indexWhere((b) => b.id == 'pb_breaker');
      if (pbBadgeIndex != -1 && !badges[pbBadgeIndex].isEarned) {
        badges[pbBadgeIndex] = badges[pbBadgeIndex].copyWith(isEarned: true, earnedDate: DateTime.now());
        newEarnedBadges.add(badges[pbBadgeIndex]);
      }
    }

    await _profileRepository.updateBadges(badges);
    
    final newPb = PersonalBest(
      paceSecondsPerKm1k: new1k,
      paceSecondsPerKm3k: new3k,
      paceSecondsPerKm5k: new5k,
      paceSecondsPerKm10k: new10k,
    );
    await _profileRepository.updatePersonalBests(newPb);

    return RunEvaluationResult(
      newBadges: newEarnedBadges,
      newPb1k: newPb1k,
      newPb3k: newPb3k,
      newPb5k: newPb5k,
      newPb10k: newPb10k,
    );
  }
}
