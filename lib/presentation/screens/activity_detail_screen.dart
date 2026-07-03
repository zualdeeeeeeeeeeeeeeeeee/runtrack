import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/models/run_activity.dart';
import '../providers/repository_providers.dart';

class ActivityDetailScreen extends ConsumerStatefulWidget {
  final String activityId;
  const ActivityDetailScreen({super.key, required this.activityId});

  @override
  ConsumerState<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends ConsumerState<ActivityDetailScreen> {
  final MapController _mapController = MapController();
  RunActivity? _runActivity;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRun();
  }

  Future<void> _loadRun() async {
    final repo = ref.read(runRepositoryProvider);
    final run = await repo.getRunById(widget.activityId);
    if (mounted) {
      setState(() {
        _runActivity = run;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_runActivity == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Aktivitas')),
        body: const Center(child: Text('Data tidak ditemukan')),
      );
    }

    final routePoints = _runActivity!.route.map((p) => LatLng(p.latitude, p.longitude)).toList();
    
    final paceM = _runActivity!.paceSecondsPerKm ~/ 60;
    final paceS = _runActivity!.paceSecondsPerKm % 60;
    final durM = _runActivity!.durationSeconds ~/ 60;
    final durS = _runActivity!.durationSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_runActivity!.type.displayName} - ${DateFormat('dd MMM yyyy').format(_runActivity!.date)}'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 250,
            child: IgnorePointer(
              ignoring: true, // Disable interaction like the previous GoogleMap implementation
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: routePoints.isNotEmpty ? routePoints.first : const LatLng(-6.200000, 106.816666),
                  initialZoom: 15,
                  initialCameraFit: routePoints.length > 1 ? CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints(routePoints),
                    padding: const EdgeInsets.all(50),
                  ) : null,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.runtrack',
                  ),
                  if (routePoints.isNotEmpty)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: routePoints,
                          color: AppColors.primaryContainer,
                          strokeWidth: 5,
                        )
                      ],
                    ),
                  if (routePoints.isNotEmpty)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: routePoints.first,
                          width: 20,
                          height: 20,
                          child: _buildStartFinishMarker(Colors.green),
                        ),
                        Marker(
                          point: routePoints.last,
                          width: 20,
                          height: 20,
                          child: _buildStartFinishMarker(Colors.red),
                        ),
                      ],
                    )
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildStatItem('Jarak', '${_runActivity!.distanceKm.toStringAsFixed(2)} KM')),
                      Expanded(child: _buildStatItem('Durasi', '$durM:${durS.toString().padLeft(2, '0')}')),
                      Expanded(child: _buildStatItem('Pace', '$paceM:${paceS.toString().padLeft(2, '0')}/km')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem('Kalori', '${_runActivity!.calories} Kkal')),
                      Expanded(child: _buildStatItem('Kecepatan Maks', '${_runActivity!.maxSpeedKmH} km/jam')),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text('Split per KM', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  if (_runActivity!.splits.isEmpty)
                    const Text('Tidak ada data split.', style: TextStyle(color: AppColors.onSurfaceVariant))
                  else
                    ..._runActivity!.splits.entries.map((e) {
                      final m = e.value ~/ 60;
                      final s = e.value % 60;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('KM ${e.key}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('$m:${s.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 16, color: AppColors.onSurfaceVariant)),
                          ],
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.onSurface)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
      ],
    );
  }
}

Widget _buildStartFinishMarker(Color color) {
  return Container(
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
    ),
  );
}
