import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_colors.dart';
import '../providers/active_run_provider.dart';
import '../../domain/models/run_activity.dart';

class RunScreen extends ConsumerStatefulWidget {
  const RunScreen({super.key});

  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  final MapController _mapController = MapController();
  LatLng _initialCenter = const LatLng(-6.200000, 106.816666); // Jakarta as default
  Marker? _currentPositionMarker;
  RunActivityType _selectedType = RunActivityType.run;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(activeRunProvider.notifier).requestPermissions().then((_) {
        _getCurrentLocation();
      });
    });
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return;

    try {
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      if (mounted) {
        setState(() {
          _initialCenter = LatLng(position.latitude, position.longitude);
          _currentPositionMarker = Marker(
            point: _initialCenter,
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
          );
        });
        _mapController.move(_initialCenter, 17);
      }
    } catch (e) {
      // Ignored for now if failed to get location
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: 15,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.runtrack',
              ),
              if (_currentPositionMarker != null)
                MarkerLayer(markers: [_currentPositionMarker!]),
            ],
          ),
          
          Positioned(
            top: 50,
            left: 20,
            child: Text('Siap Bergerak?', style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.onSurface, 
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.white.withOpacity(0.8), blurRadius: 10)]
            )),
          ),

          Positioned(
            top: 100,
            left: 20,
            right: 20,
            child: SegmentedButton<RunActivityType>(
              segments: const [
                ButtonSegment(value: RunActivityType.run, label: Text('Lari'), icon: Icon(Icons.directions_run)),
                ButtonSegment(value: RunActivityType.walk, label: Text('Jalan'), icon: Icon(Icons.directions_walk)),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<RunActivityType> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                });
              },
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
                      _buildInfoColumn('Pace Saat Ini', '0:00/km'),
                      _buildInfoColumn('Jarak', '0.00 km'),
                      _buildInfoColumn('Durasi', '00:00:00'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        ref.read(activeRunProvider.notifier).reset();
                        ref.read(activeRunProvider.notifier).startRun(type: _selectedType);
                        context.go('/run/active');
                      },
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: Text('Mulai ${_selectedType.displayName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 180.0),
        child: FloatingActionButton(
          heroTag: 'my_location',
          backgroundColor: AppColors.surface,
          child: const Icon(Icons.my_location, color: AppColors.primary),
          onPressed: () {
            _getCurrentLocation();
          },
        ),
      ),
    );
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
