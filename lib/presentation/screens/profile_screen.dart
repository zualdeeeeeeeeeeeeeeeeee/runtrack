import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profileState = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          )
        ],
      ),
      body: profileState.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => ref.read(profileProvider.notifier).loadData(),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildProfileHeader(context, authState),
                const SizedBox(height: 32),
                _buildStatsGrid(profileState),
                const SizedBox(height: 32),
                _buildPersonalBest(context, profileState),
                const SizedBox(height: 32),
                _buildBadges(context, profileState),
              ],
            ),
          ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, AuthState state) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person, size: 64, color: AppColors.primaryContainer),
        ),
        const SizedBox(height: 16),
        Text(state.user?.fullName ?? 'Pelari RunTrack', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(state.user?.email ?? 'user@runtrack.id', style: const TextStyle(color: AppColors.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildStatsGrid(ProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Statistik Keseluruhan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatBox('Total KM', state.stats.totalDistanceKm.toStringAsFixed(1), Icons.map)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatBox('Aktivitas', '${state.stats.totalActivities}', Icons.directions_run)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatBox('Streak', '${state.stats.currentStreakDays} Hari', Icons.local_fire_department)),
          ],
        )
      ],
    );
  }

  Widget _buildStatBox(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildPersonalBest(BuildContext context, ProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personal Best', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            children: [
              _buildPbItem('1 KM', state.pb.paceSecondsPerKm1k),
              const Divider(height: 1),
              _buildPbItem('3 KM', state.pb.paceSecondsPerKm3k),
              const Divider(height: 1),
              _buildPbItem('5 KM', state.pb.paceSecondsPerKm5k),
              const Divider(height: 1),
              _buildPbItem('10 KM', state.pb.paceSecondsPerKm10k),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPbItem(String distance, int paceSeconds) {
    String paceStr = '-:--/km';
    if (paceSeconds > 0) {
      final m = paceSeconds ~/ 60;
      final s = paceSeconds % 60;
      paceStr = '$m:${s.toString().padLeft(2, '0')}/km';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.amber, size: 20),
              const SizedBox(width: 8),
              Text(distance, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          Text(paceStr, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildBadges(BuildContext context, ProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Badge Pencapaian', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.8,
          ),
          itemCount: state.badges.length,
          itemBuilder: (context, index) {
            final badge = state.badges[index];
            return Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: badge.isEarned ? AppColors.primaryContainer.withOpacity(0.1) : AppColors.surfaceVariant.withOpacity(0.5),
                    shape: BoxShape.circle,
                    border: Border.all(color: badge.isEarned ? AppColors.primaryContainer : Colors.transparent, width: 2),
                  ),
                  child: Icon(
                    Icons.military_tech, // Mock icon
                    color: badge.isEarned ? Colors.amber : AppColors.outlineVariant,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  badge.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: badge.isEarned ? AppColors.onSurface : AppColors.outline,
                  ),
                ),
              ],
            );
          },
        )
      ],
    );
  }
}
