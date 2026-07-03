class PersonalBest {
  final int paceSecondsPerKm1k;
  final int paceSecondsPerKm3k;
  final int paceSecondsPerKm5k;
  final int paceSecondsPerKm10k;

  PersonalBest({
    required this.paceSecondsPerKm1k,
    required this.paceSecondsPerKm3k,
    required this.paceSecondsPerKm5k,
    required this.paceSecondsPerKm10k,
  });

  factory PersonalBest.fromJson(Map<String, dynamic> json) {
    return PersonalBest(
      paceSecondsPerKm1k: json['paceSecondsPerKm1k'] ?? 0,
      paceSecondsPerKm3k: json['paceSecondsPerKm3k'] ?? 0,
      paceSecondsPerKm5k: json['paceSecondsPerKm5k'] ?? 0,
      paceSecondsPerKm10k: json['paceSecondsPerKm10k'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paceSecondsPerKm1k': paceSecondsPerKm1k,
      'paceSecondsPerKm3k': paceSecondsPerKm3k,
      'paceSecondsPerKm5k': paceSecondsPerKm5k,
      'paceSecondsPerKm10k': paceSecondsPerKm10k,
    };
  }

  factory PersonalBest.empty() {
    return PersonalBest(
      paceSecondsPerKm1k: 0,
      paceSecondsPerKm3k: 0,
      paceSecondsPerKm5k: 0,
      paceSecondsPerKm10k: 0,
    );
  }

  PersonalBest copyWith({
    int? paceSecondsPerKm1k,
    int? paceSecondsPerKm3k,
    int? paceSecondsPerKm5k,
    int? paceSecondsPerKm10k,
  }) {
    return PersonalBest(
      paceSecondsPerKm1k: paceSecondsPerKm1k ?? this.paceSecondsPerKm1k,
      paceSecondsPerKm3k: paceSecondsPerKm3k ?? this.paceSecondsPerKm3k,
      paceSecondsPerKm5k: paceSecondsPerKm5k ?? this.paceSecondsPerKm5k,
      paceSecondsPerKm10k: paceSecondsPerKm10k ?? this.paceSecondsPerKm10k,
    );
  }
}
