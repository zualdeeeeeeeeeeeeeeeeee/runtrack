import 'dart:convert';
import '../../domain/models/stats_and_badge.dart';
import '../../domain/models/personal_best.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/shared_prefs_service.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SharedPrefsService _prefsService;
  static const String _statsKey = 'user_stats';
  static const String _badgesKey = 'user_badges';
  static const String _pbKey = 'user_personal_best';

  ProfileRepositoryImpl(this._prefsService);

  @override
  Future<UserStats> getUserStats() async {
    final statsStr = _prefsService.getString(_statsKey);
    if (statsStr != null) {
      return UserStats.fromJson(jsonDecode(statsStr));
    }
    return UserStats.empty();
  }

  @override
  Future<void> updateUserStats(UserStats stats) async {
    await _prefsService.setString(_statsKey, jsonEncode(stats.toJson()));
  }

  @override
  Future<List<Badge>> getBadges() async {
    final badgesStr = _prefsService.getString(_badgesKey);
    if (badgesStr != null) {
      final List<dynamic> badgesJson = jsonDecode(badgesStr);
      return badgesJson.map((json) => Badge.fromJson(json)).toList();
    }
    return _getDefaultBadges();
  }

  @override
  Future<void> updateBadges(List<Badge> badges) async {
    await _prefsService.setString(_badgesKey, jsonEncode(badges.map((b) => b.toJson()).toList()));
  }

  @override
  Future<PersonalBest> getPersonalBests() async {
    final pbStr = _prefsService.getString(_pbKey);
    if (pbStr != null) {
      return PersonalBest.fromJson(jsonDecode(pbStr));
    }
    return PersonalBest.empty();
  }

  @override
  Future<void> updatePersonalBests(PersonalBest pb) async {
    await _prefsService.setString(_pbKey, jsonEncode(pb.toJson()));
  }

  List<Badge> _getDefaultBadges() {
    return [
      Badge(id: 'first_run', name: 'Lari Pertama', description: 'Menyelesaikan aktivitas pertama.', iconAsset: 'assets/badges/first_run.png', isEarned: false),
      Badge(id: '5km', name: '5 KM Pertama', description: 'Menyelesaikan lari 5 km.', iconAsset: 'assets/badges/5km.png', isEarned: false),
      Badge(id: '50km_total', name: 'Total 50 KM', description: 'Akumulasi lari mencapai 50 km.', iconAsset: 'assets/badges/50km.png', isEarned: false),
      Badge(id: '100km_total', name: 'Total 100 KM', description: 'Akumulasi lari mencapai 100 km.', iconAsset: 'assets/badges/100km.png', isEarned: false),
      Badge(id: 'streak_7', name: 'Streak 7 Hari', description: 'Lari 7 hari berturut-turut.', iconAsset: 'assets/badges/streak.png', isEarned: false),
      Badge(id: 'pb_breaker', name: 'Personal Best', description: 'Mencetak pace terbaik.', iconAsset: 'assets/badges/pb.png', isEarned: false),
    ];
  }
}
