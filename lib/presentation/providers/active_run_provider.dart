import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/models/run_activity.dart';

class ActiveRunState {
  final bool isRunning;
  final bool isPaused;
  final RunActivityType activityType;
  final int durationSeconds;
  final double distanceKm;
  final List<LatLng> routePoints;
  final Position? currentPosition;

  ActiveRunState({
    this.isRunning = false,
    this.isPaused = false,
    this.activityType = RunActivityType.run,
    this.durationSeconds = 0,
    this.distanceKm = 0.0,
    this.routePoints = const [],
    this.currentPosition,
  });

  int get paceSecondsPerKm => distanceKm > 0 ? (durationSeconds / distanceKm).round() : 0;
  int get calories => (distanceKm * (activityType == RunActivityType.walk ? 50 : 65)).round(); // ~50 kcal/km walk, ~65 kcal/km run

  ActiveRunState copyWith({
    bool? isRunning,
    bool? isPaused,
    RunActivityType? activityType,
    int? durationSeconds,
    double? distanceKm,
    List<LatLng>? routePoints,
    Position? currentPosition,
  }) {
    return ActiveRunState(
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      activityType: activityType ?? this.activityType,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
      routePoints: routePoints ?? this.routePoints,
      currentPosition: currentPosition ?? this.currentPosition,
    );
  }
}

class ActiveRunNotifier extends Notifier<ActiveRunState> {
@override ActiveRunState build() => ActiveRunState();

  Timer? _timer;
  StreamSubscription<Position>? _positionStream;

  Future<void> requestPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
  }

  void _startLocationStream() {
    _positionStream?.cancel();
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 1,
      ),
    ).listen((Position position) {
      _updatePosition(position);
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(durationSeconds: state.durationSeconds + 1);
    });
  }

  void startRun({RunActivityType type = RunActivityType.run}) {
    if (state.isRunning && !state.isPaused) return;

    state = state.copyWith(isRunning: true, isPaused: false, activityType: type);
    _startTimer();
    _startLocationStream();
  }

  void pauseRun() {
    state = state.copyWith(isPaused: true);
    _timer?.cancel();
    _positionStream?.cancel();
  }

  void resumeRun() {
    state = state.copyWith(isPaused: false);
    _startTimer();
    _startLocationStream();
  }

  void stopRun() {
    state = state.copyWith(isRunning: false, isPaused: false);
    _timer?.cancel();
    _positionStream?.cancel();
  }

  void reset() {
    stopRun();
    state = ActiveRunState();
  }

  void _updatePosition(Position position) {
    if (state.isPaused || !state.isRunning) return;

    final newPoint = LatLng(position.latitude, position.longitude);
    double addedDistance = 0.0;

    if (state.routePoints.isNotEmpty) {
      final lastPoint = state.routePoints.last;
      addedDistance = Geolocator.distanceBetween(
        lastPoint.latitude, lastPoint.longitude,
        newPoint.latitude, newPoint.longitude,
      ) / 1000.0; // convert meters to km
    }

    state = state.copyWith(
      currentPosition: position,
      routePoints: [...state.routePoints, newPoint],
      distanceKm: state.distanceKm + addedDistance,
    );
  }

  RunActivity createRunActivity() {
    final route = state.routePoints.map((p) => LocationPoint(p.latitude, p.longitude)).toList();
    
    return RunActivity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: state.activityType,
      date: DateTime.now(),
      distanceKm: state.distanceKm,
      durationSeconds: state.durationSeconds,
      paceSecondsPerKm: state.paceSecondsPerKm,
      calories: state.calories,
      maxSpeedKmH: state.activityType == RunActivityType.walk ? 5.5 : 12.5,
      route: route,
      splits: {},
    );
  }
}

final activeRunProvider = NotifierProvider<ActiveRunNotifier, ActiveRunState>(() {
  return ActiveRunNotifier();
});
