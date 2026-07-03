import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/run_activity.dart';
import '../../domain/models/stats_and_badge.dart';
import 'repository_providers.dart';

class HomeState {
  final UserStats stats;
  final List<RunActivity> recentRuns;
  final bool isLoading;

  HomeState({
    required this.stats,
    required this.recentRuns,
    this.isLoading = false,
  });
}

class HomeNotifier extends Notifier<HomeState> {
  @override 
  HomeState build() {
    Future.microtask(() => loadData()); 
    return HomeState(stats: UserStats.empty(), recentRuns: [], isLoading: true);
  }

  Future<void> loadData() async {
    state = HomeState(stats: state.stats, recentRuns: state.recentRuns, isLoading: true);
    
    final profileRepo = ref.read(profileRepositoryProvider);
    final runRepo = ref.read(runRepositoryProvider);

    final stats = await profileRepo.getUserStats();
    final allRuns = await runRepo.getAllRuns();
    final recentRuns = allRuns.take(5).toList();

    state = HomeState(stats: stats, recentRuns: recentRuns, isLoading: false);
  }
}

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(() {
  return HomeNotifier();
});
