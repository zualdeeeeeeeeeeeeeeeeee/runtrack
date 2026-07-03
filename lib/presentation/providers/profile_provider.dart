import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/stats_and_badge.dart';
import '../../domain/models/personal_best.dart';
import 'repository_providers.dart';

class ProfileState {
  final UserStats stats;
  final PersonalBest pb;
  final List<Badge> badges;
  final bool isLoading;

  ProfileState({
    required this.stats,
    required this.pb,
    required this.badges,
    this.isLoading = false,
  });

  ProfileState copyWith({
    UserStats? stats,
    PersonalBest? pb,
    List<Badge>? badges,
    bool? isLoading,
  }) {
    return ProfileState(
      stats: stats ?? this.stats,
      pb: pb ?? this.pb,
      badges: badges ?? this.badges,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ProfileNotifier extends Notifier<ProfileState> {
  @override ProfileState build() {
    Future.microtask(() => loadData()); return ProfileState(stats: UserStats.empty(), pb: PersonalBest.empty(), badges: [], isLoading: true);
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true);
    
    final repo = ref.read(profileRepositoryProvider);

    final stats = await repo.getUserStats();
    final pb = await repo.getPersonalBests();
    final badges = await repo.getBadges();

    state = state.copyWith(
      stats: stats,
      pb: pb,
      badges: badges,
      isLoading: false,
    );
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, ProfileState>(() {
  return ProfileNotifier();
});

