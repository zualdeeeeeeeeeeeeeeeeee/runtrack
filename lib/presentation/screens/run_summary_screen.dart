import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/models/run_activity.dart';
import '../providers/repository_providers.dart';

class RunSummaryScreen extends ConsumerStatefulWidget {
  final String? runId;
  const RunSummaryScreen({super.key, this.runId});

  @override
  ConsumerState<RunSummaryScreen> createState() => _RunSummaryScreenState();
}

class _RunSummaryScreenState extends ConsumerState<RunSummaryScreen> {
  final MapController _mapController = MapController();
  RunActivity? _runActivity;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRun();
  }

  Future<void> _loadRun() async {
    if (widget.runId == null) return;
    final repo = ref.read(runRepositoryProvider);
    final run = await repo.getRunById(widget.runId!);
    if (mounted) {
      setState(() {
        _runActivity = run;
        _isLoading = false;
      });
    }
  }

  Future<void> _exportPng() async {
    if (_runActivity == null) return;
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sedang membuat PNG...')));

    try {
      final screenshotController = ScreenshotController();
      
      final bytes = await screenshotController.captureFromWidget(
        Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Theme(
            data: Theme.of(context),
            child: Material(
              color: Colors.transparent,
              child: RunSummaryCard(run: _runActivity!),
            ),
          ),
        ),
        delay: const Duration(milliseconds: 200),
        context: context,
      );

      final result = await ImageGallerySaverPlus.saveImage(
        bytes,
        quality: 100,
        name: "RunTrack_${_runActivity!.id}",
      );

      if (mounted) {
        if (result != null && result['isSuccess'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PNG berhasil disimpan ke galeri')));
        } else {
          // Fallback to Share sheet
          await Share.shareXFiles(
            [XFile.fromData(bytes, mimeType: 'image/png', name: 'runtrack_${_runActivity!.id}.png')],
            text: 'Statistik Lari Saya',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_runActivity == null) {
      return const Scaffold(body: Center(child: Text('Data tidak ditemukan')));
    }

    final routePoints = _runActivity!.route.map((p) => LatLng(p.latitude, p.longitude)).toList();
    
    final paceM = _runActivity!.paceSecondsPerKm ~/ 60;
    final paceS = _runActivity!.paceSecondsPerKm % 60;
    final durM = _runActivity!.durationSeconds ~/ 60;
    final durS = _runActivity!.durationSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: Text('Ringkasan ${_runActivity!.type.displayName}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/home'),
        ),
      ),
      // Kita hapus Stack raksasa yang bikin nge-lag, langsung pakai Column
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: routePoints.isNotEmpty ? routePoints.first : const LatLng(-6.200000, 106.816666),
                initialZoom: 15,
                initialCameraFit: routePoints.length > 1 ? CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(routePoints),
                  padding: const EdgeInsets.all(50),
                ) : null,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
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
                      ),
                    ],
                  ),
                if (routePoints.isNotEmpty)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: routePoints.first,
                        width: 20,
                        height: 20,
                        child: _buildStartFinishMarker(Colors.green), // Start
                      ),
                      Marker(
                        point: routePoints.last,
                        width: 20,
                        height: 20,
                        child: _buildStartFinishMarker(Colors.red), // Finish
                      ),
                    ],
                  )
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Statistik ${_runActivity!.type.displayName}', style: Theme.of(context).textTheme.headlineMedium),
                      Text(DateFormat('dd MMM yyyy').format(_runActivity!.date), style: const TextStyle(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 24),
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
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _exportPng,
                      icon: const Icon(Icons.download),
                      label: const Text('Unduh PNG'),
                    ),
                  )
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

class RunSummaryCard extends StatelessWidget {
  final RunActivity run;
  const RunSummaryCard({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final durM = run.durationSeconds ~/ 60;
    final durS = run.durationSeconds % 60;
    final paceM = run.paceSecondsPerKm ~/ 60;
    final paceS = run.paceSecondsPerKm % 60;
    final dateStr = DateFormat('dd MMMM yyyy', 'id_ID').format(run.date);

    return Container(
      width: 400,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.directions_run, color: Colors.white, size: 36),
              const SizedBox(width: 8),
              const Text(
                'RUNTRACK',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            dateStr,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 32),

          Text(
            '${run.distanceKm.toStringAsFixed(2)} KM',
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCol('Waktu', '$durM:${durS.toString().padLeft(2, '0')}'),
              _buildStatCol('Pace', '$paceM:${paceS.toString().padLeft(2, '0')}'),
              _buildStatCol('Kalori', '${run.calories}'),
            ],
          ),
          const SizedBox(height: 40),

          Container(
            width: double.infinity,
            height: 200,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: CustomPaint(
              painter: RoutePainter(run.route.map((p) => LatLng(p.latitude, p.longitude)).toList()),
            ),
          ),
          const SizedBox(height: 32),

          const Text(
            'Generated by RunTrack App',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCol(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class RoutePainter extends CustomPainter {
  final List<LatLng> route;
  
  RoutePainter(this.route);

  @override
  void paint(Canvas canvas, Size size) {
    if (route.isEmpty) return;

    double minLat = route.first.latitude;
    double maxLat = route.first.latitude;
    double minLng = route.first.longitude;
    double maxLng = route.first.longitude;

    for (var point in route) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final latRange = maxLat - minLat;
    final lngRange = maxLng - minLng;
    
    const paddingX = 10.0;
    const paddingY = 10.0;
    final drawWidth = size.width - paddingX * 2;
    final drawHeight = size.height - paddingY * 2;

    Offset getOffset(LatLng p) {
      final x = lngRange == 0 ? drawWidth / 2 : (p.longitude - minLng) / lngRange * drawWidth;
      final y = latRange == 0 ? drawHeight / 2 : (maxLat - p.latitude) / latRange * drawHeight;
      return Offset(x + paddingX, y + paddingY);
    }

    final path = ui.Path();
    path.moveTo(getOffset(route.first).dx, getOffset(route.first).dy);
    for (int i = 1; i < route.length; i++) {
      final pt = getOffset(route[i]);
      path.lineTo(pt.dx, pt.dy);
    }

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);

    final startPaint = Paint()..color = Colors.lightGreenAccent..style = PaintingStyle.fill;
    canvas.drawCircle(getOffset(route.first), 8.0, startPaint);
    
    final finishPaint = Paint()..color = Colors.redAccent..style = PaintingStyle.fill;
    canvas.drawCircle(getOffset(route.last), 8.0, finishPaint);
  }

  @override
  bool shouldRepaint(covariant RoutePainter oldDelegate) => true;
}
