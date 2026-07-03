class Badge {
  final String id;
  final String name;
  final String description;
  final String iconAsset;
  final bool isEarned;
  final DateTime? earnedDate;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconAsset,
    required this.isEarned,
    this.earnedDate,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      iconAsset: json['iconAsset'],
      isEarned: json['isEarned'],
      earnedDate: json['earnedDate'] != null ? DateTime.parse(json['earnedDate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'iconAsset': iconAsset,
      'isEarned': isEarned,
      'earnedDate': earnedDate?.toIso8601String(),
    };
  }

  Badge copyWith({
    String? id,
    String? name,
    String? description,
    String? iconAsset,
    bool? isEarned,
    DateTime? earnedDate,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconAsset: iconAsset ?? this.iconAsset,
      isEarned: isEarned ?? this.isEarned,
      earnedDate: earnedDate ?? this.earnedDate,
    );
  }
}

class UserStats {
  final double totalDistanceKm;
  final int totalActivities;
  final int totalCalories;
  final int currentStreakDays;

  UserStats({
    required this.totalDistanceKm,
    required this.totalActivities,
    required this.totalCalories,
    required this.currentStreakDays,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalDistanceKm: json['totalDistanceKm'] ?? 0.0,
      totalActivities: json['totalActivities'] ?? 0,
      totalCalories: json['totalCalories'] ?? 0,
      currentStreakDays: json['currentStreakDays'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalDistanceKm': totalDistanceKm,
      'totalActivities': totalActivities,
      'totalCalories': totalCalories,
      'currentStreakDays': currentStreakDays,
    };
  }
  
  factory UserStats.empty() {
    return UserStats(
      totalDistanceKm: 0,
      totalActivities: 0,
      totalCalories: 0,
      currentStreakDays: 0,
    );
  }
}
