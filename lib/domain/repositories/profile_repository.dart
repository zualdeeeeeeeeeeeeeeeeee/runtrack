import '../models/stats_and_badge.dart';
import '../models/personal_best.dart';

abstract class ProfileRepository {
  Future<UserStats> getUserStats();
  Future<void> updateUserStats(UserStats stats);
  
  Future<List<Badge>> getBadges();
  Future<void> updateBadges(List<Badge> badges);

  Future<PersonalBest> getPersonalBests();
  Future<void> updatePersonalBests(PersonalBest pb);
}
