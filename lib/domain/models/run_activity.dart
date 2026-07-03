import 'dart:convert';

enum RunActivityType {
  run,
  walk;

  String get displayName {
    switch (this) {
      case RunActivityType.run:
        return 'Lari';
      case RunActivityType.walk:
        return 'Jalan';
    }
  }

  static RunActivityType fromString(String val) {
    return RunActivityType.values.firstWhere((e) => e.name == val, orElse: () => RunActivityType.run);
  }
}

class LocationPoint {
  final double latitude;
  final double longitude;

  LocationPoint(this.latitude, this.longitude);

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(json['lat'], json['lng']);
  }

  Map<String, dynamic> toJson() {
    return {'lat': latitude, 'lng': longitude};
  }
}

class RunActivity {
  final String id;
  final RunActivityType type;
  final DateTime date;
  final double distanceKm;
  final int durationSeconds;
  final int paceSecondsPerKm;
  final int calories;
  final double maxSpeedKmH;
  final List<LocationPoint> route;
  final Map<int, int> splits; // km index (1, 2, 3...) -> duration in seconds

  RunActivity({
    required this.id,
    this.type = RunActivityType.run,
    required this.date,
    required this.distanceKm,
    required this.durationSeconds,
    required this.paceSecondsPerKm,
    required this.calories,
    required this.maxSpeedKmH,
    required this.route,
    required this.splits,
  });

  factory RunActivity.fromJson(Map<String, dynamic> json) {
    return RunActivity(
      id: json['id'],
      type: json['type'] != null ? RunActivityType.fromString(json['type']) : RunActivityType.run,
      date: DateTime.parse(json['date']),
      distanceKm: json['distanceKm'],
      durationSeconds: json['durationSeconds'],
      paceSecondsPerKm: json['paceSecondsPerKm'],
      calories: json['calories'],
      maxSpeedKmH: json['maxSpeedKmH'],
      route: (json['route'] as List).map((e) => LocationPoint.fromJson(e)).toList(),
      splits: (json['splits'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(int.parse(key), value as int),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'date': date.toIso8601String(),
      'distanceKm': distanceKm,
      'durationSeconds': durationSeconds,
      'paceSecondsPerKm': paceSecondsPerKm,
      'calories': calories,
      'maxSpeedKmH': maxSpeedKmH,
      'route': route.map((e) => e.toJson()).toList(),
      'splits': splits.map((key, value) => MapEntry(key.toString(), value)),
    };
  }
}
