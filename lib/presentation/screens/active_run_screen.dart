import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_colors.dart';
import '../providers/active_run_provider.dart';
import '../providers/repository_providers.dart';

class ActiveRunScreen extends ConsumerStatefulWidget {
  const ActiveRunScreen({super.key});

  @override
  ConsumerState<ActiveRunScreen> createState() => _ActiveRunScreenState();
}

class _ActiveRunScreenState extends ConsumerState<ActiveRunScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final runState = ref.watch(activeRunProvider);

    ref.listen<ActiveRunState>(activeRunProvider, (previous, next) {
      if (next.currentPosition != null && 
         (previous?.currentPosition?.latitude != next.currentPosition?.latitude || 
          previous?.currentPosition?.longitude != next.currentPosition?.longitude)) {
        final currentLatLng = LatLng(next.currentPosition!.latitude, next.currentPosition!.longitude);
        _mapController.move(currentLatLng, 17.0);
      }
    });

    final initialCenter = runState.currentPosition != null 
        ? LatLng(runState.currentPosition!.latitude, runState.currentPosition!.longitude)
        : (runState.routePoints.isNotEmpty ? runState.routePoints.first : const LatLng(-6.200000, 106.816666));

    final duration = Duration(seconds: runState.durationSeconds);
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    final s = duration.inSeconds.remainder(60);
    final durationStr = "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";

    final paceM = runState.paceSecondsPerKm ~/ 60;
    final paceS = runState.paceSecondsPerKm % 60;
    final paceStr = "$paceM:${paceS.toString().padLeft(2, '0')}/km";

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 17,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.runtrack',
              ),
              if (runState.routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: runState.routePoints,
                      color: AppColors.primaryContainer,
                      strokeWidth: 5,
                    ),
                  ],
                ),
              if (runState.currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(runState.currentPosition!.latitude, runState.currentPosition!.longitude),
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          Positioned(
            top: 50,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Sedang ${runState.activityType.displayName}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('Jarak', '${runState.distanceKm.toStringAsFixed(2)} km'),
                      _buildInfoColumn('Pace', paceStr),
                      _buildInfoColumn('Kalori', '${runState.calories} kkal'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(durationStr, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.primary, fontFeatures: [FontFeature.tabularFigures()])),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (!runState.isPaused)
                        FloatingActionButton.large(
                          heroTag: 'pause',
                          backgroundColor: Colors.amber,
                          onPressed: () => ref.read(activeRunProvider.notifier).pauseRun(),
                          child: const Icon(Icons.pause, color: Colors.white, size: 36),
                        )
                      else ...[
                        FloatingActionButton.large(
                          heroTag: 'resume',
                          backgroundColor: AppColors.primaryContainer,
                          onPressed: () => ref.read(activeRunProvider.notifier).resumeRun(),
                          child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                        ),
                        FloatingActionButton.large(
                          heroTag: 'stop',
                          backgroundColor: AppColors.error,
                          onPressed: _finishRun,
                          child: const Icon(Icons.stop, color: Colors.white, size: 36),
                        ),
                      ]
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _finishRun() async {
    final notifier = ref.read(activeRunProvider.notifier);
    notifier.pauseRun(); // pause temporarily
    final run = notifier.createRunActivity();
    
    // Save to repo
    final runRepo = ref.read(runRepositoryProvider);
    await runRepo.saveRun(run);

    // Evaluate PB/Badges
    final evalService = ref.read(runEvaluationServiceProvider);
    final result = await evalService.evaluateRun(run);

    notifier.stopRun();
    
    if (mounted) {
      context.go('/run/summary', extra: run.id);
      
      if (result.hasAnyNewRecord) {
        // Show PB dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('🎉 Rekor Baru!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (result.newPb1k || result.newPb3k || result.newPb5k || result.newPb10k)
                  const Text('Selamat, Anda memecahkan rekor Personal Best Anda!'),
                if (result.newBadges.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Badge Baru:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...result.newBadges.map((b) => ListTile(
                    leading: const Icon(Icons.military_tech, color: Colors.amber),
                    title: Text(b.name),
                  )),
                ]
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Tutup'),
              )
            ],
          )
        );
      }
    }
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
      ],
    );
  }
}
