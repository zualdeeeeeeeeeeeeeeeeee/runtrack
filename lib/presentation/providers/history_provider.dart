import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/run_activity.dart';
import '../../domain/models/stats_and_badge.dart';
import 'repository_providers.dart';

enum HistoryFilter { today, thisWeek, thisMonth, all }

class HistoryState {
  final List<RunActivity> allRuns;
  final List<RunActivity> filteredRuns;
  final HistoryFilter currentFilter;
  final UserStats stats;
  final bool isLoading;

  HistoryState({
    required this.allRuns,
    required this.filteredRuns,
    this.currentFilter = HistoryFilter.all,
    required this.stats,
    this.isLoading = false,
  });

  HistoryState copyWith({
    List<RunActivity>? allRuns,
    List<RunActivity>? filteredRuns,
    HistoryFilter? currentFilter,
    UserStats? stats,
    bool? isLoading,
  }) {
    return HistoryState(
      allRuns: allRuns ?? this.allRuns,
      filteredRuns: filteredRuns ?? this.filteredRuns,
      currentFilter: currentFilter ?? this.currentFilter,
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HistoryNotifier extends Notifier<HistoryState> {
  @override HistoryState build() {
  Future.microtask(() => loadData()); return HistoryState(allRuns: [], filteredRuns: [], stats: UserStats.empty(), isLoading: true);
  }

  Future<void> loadData() async {
    state = state.copyWith(isLoading: true);
    
    final runRepo = ref.read(runRepositoryProvider);
    final profileRepo = ref.read(profileRepositoryProvider);

    final allRuns = await runRepo.getAllRuns();
    final stats = await profileRepo.getUserStats();

    state = state.copyWith(
      allRuns: allRuns,
      filteredRuns: _applyFilter(allRuns, state.currentFilter),
      stats: stats,
      isLoading: false,
    );
  }

  void setFilter(HistoryFilter filter) {
    state = state.copyWith(
      currentFilter: filter,
      filteredRuns: _applyFilter(state.allRuns, filter),
    );
  }

  List<RunActivity> _applyFilter(List<RunActivity> runs, HistoryFilter filter) {
    final now = DateTime.now();
    switch (filter) {
      case HistoryFilter.today:
        return runs.where((r) => r.date.year == now.year && r.date.month == now.month && r.date.day == now.day).toList();
      case HistoryFilter.thisWeek:
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return runs.where((r) => r.date.isAfter(startOfWeek) || r.date.isAtSameMomentAs(startOfWeek)).toList();
      case HistoryFilter.thisMonth:
        return runs.where((r) => r.date.year == now.year && r.date.month == now.month).toList();
      case HistoryFilter.all:
        return runs;
    }
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, HistoryState>(() {
  return HistoryNotifier();
});

