import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final homeState = ref.watch(homeProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, ${user?.fullName ?? "Pelari"}', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: homeState.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => ref.read(homeProvider.notifier).loadData(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildTodayStatsCard(context, homeState),
                const SizedBox(height: 24),
                _buildWeeklyChart(context),
                const SizedBox(height: 24),
                _buildRecentActivities(context, homeState),
              ],
            ),
          ),
    );
  }

  Widget _buildTodayStatsCard(BuildContext context, HomeState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik Hari Ini', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.onPrimaryContainer)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Jarak', '${state.stats.totalDistanceKm.toStringAsFixed(2)} km', Icons.directions_run),
              _buildStatItem('Durasi', '${(state.stats.totalActivities * 30)} m', Icons.timer), // mock calc
              _buildStatItem('Kalori', '${state.stats.totalCalories} kcal', Icons.local_fire_department),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.onPrimaryContainer, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: AppColors.onPrimaryContainer.withOpacity(0.8), fontSize: 12)),
      ],
    );
  }

  Widget _buildWeeklyChart(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Statistik Mingguan', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 10,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(days[value.toInt()], style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              barGroups: [
                _makeGroupData(0, 5),
                _makeGroupData(1, 6.5),
                _makeGroupData(2, 0),
                _makeGroupData(3, 8),
                _makeGroupData(4, 3),
                _makeGroupData(5, 0),
                _makeGroupData(6, 4.2),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.primaryContainer,
          width: 16,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildRecentActivities(BuildContext context, HomeState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Aktivitas Terbaru', style: Theme.of(context).textTheme.headlineMedium),
            TextButton(
              onPressed: () => context.go('/history'),
              child: const Text('Lihat Semua'),
            )
          ],
        ),
        const SizedBox(height: 8),
        if (state.recentRuns.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('Belum ada aktivitas. Ayo mulai lari!'),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.recentRuns.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final run = state.recentRuns[index];
              final dateStr = DateFormat('dd MMM yyyy, HH:mm').format(run.date);
              final paceMin = run.paceSecondsPerKm ~/ 60;
              final paceSec = run.paceSecondsPerKm % 60;
              final durationMin = run.durationSeconds ~/ 60;
              final durationSec = run.durationSeconds % 60;

              return ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.directions_run, color: AppColors.primary),
                ),
                title: Text('${run.distanceKm.toStringAsFixed(2)} KM', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(dateStr),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$paceMin:${paceSec.toString().padLeft(2, '0')}/km', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('$durationMin:${durationSec.toString().padLeft(2, '0')}', style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12)),
                  ],
                ),
                onTap: () => context.go('/history/detail/${run.id}'),
              );
            },
          ),
      ],
    );
  }
}
