import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../providers/history_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Aktivitas'),
      ),
      body: state.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildSummaryHeader(state),
              _buildFilters(context, ref, state),
              Expanded(child: _buildList(state)),
            ],
          ),
    );
  }

  Widget _buildSummaryHeader(HistoryState state) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.primaryContainer.withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total Aktivitas', '${state.stats.totalActivities}'),
          _buildSummaryItem('Total KM', state.stats.totalDistanceKm.toStringAsFixed(2)),
          _buildSummaryItem('Total Kalori', '${state.stats.totalCalories}'),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, WidgetRef ref, HistoryState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          _buildFilterChip(ref, state, HistoryFilter.today, 'Hari Ini'),
          const SizedBox(width: 8),
          _buildFilterChip(ref, state, HistoryFilter.thisWeek, 'Minggu Ini'),
          const SizedBox(width: 8),
          _buildFilterChip(ref, state, HistoryFilter.thisMonth, 'Bulan Ini'),
          const SizedBox(width: 8),
          _buildFilterChip(ref, state, HistoryFilter.all, 'Semua'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(WidgetRef ref, HistoryState state, HistoryFilter filter, String label) {
    final isSelected = state.currentFilter == filter;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => ref.read(historyProvider.notifier).setFilter(filter),
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.onSurfaceVariant),
    );
  }

  Widget _buildList(HistoryState state) {
    if (state.filteredRuns.isEmpty) {
      return const Center(child: Text('Tidak ada riwayat aktivitas.'));
    }

    return ListView.separated(
      itemCount: state.filteredRuns.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final run = state.filteredRuns[index];
        final dateStr = DateFormat('dd MMM yyyy').format(run.date);
        final paceM = run.paceSecondsPerKm ~/ 60;
        final paceS = run.paceSecondsPerKm % 60;
        final durM = run.durationSeconds ~/ 60;
        final durS = run.durationSeconds % 60;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_run, color: AppColors.primary),
          ),
          title: Text(dateStr, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Row(
            children: [
              Text('${run.distanceKm.toStringAsFixed(2)} km'),
              const SizedBox(width: 12),
              Text('$paceM:${paceS.toString().padLeft(2, '0')}/km'),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$durM:${durS.toString().padLeft(2, '0')}', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('${run.calories} kcal', style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
            ],
          ),
          onTap: () {
            // context.go doesn't work well if we want it to push to detail from inside the shell, 
            // but we configured the router so that /history/detail/:id works.
            GoRouter.of(context).push('/history/detail/${run.id}');
          },
        );
      },
    );
  }
}
