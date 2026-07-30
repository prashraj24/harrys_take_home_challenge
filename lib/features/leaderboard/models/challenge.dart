import 'package:equatable/equatable.dart';

enum RankDirection {
  asc,
  desc;

  static RankDirection fromJson(String value) {
    return switch (value) {
      'asc' => RankDirection.asc,
      'desc' => RankDirection.desc,
      _ => throw FormatException('Unknown rank_direction: $value'),
    };
  }
}

enum ChallengeMetric {
  elapsedSeconds,
  reps;

  static ChallengeMetric fromJson(String value) {
    return switch (value) {
      'elapsed_seconds' => ChallengeMetric.elapsedSeconds,
      'reps' => ChallengeMetric.reps,
      _ => throw FormatException('Unknown metric: $value'),
    };
  }
}

final class Challenge extends Equatable {
  const Challenge({
    required this.id,
    required this.name,
    required this.sport,
    required this.proofType,
    required this.metric,
    required this.rankDirection,
    required this.opensAt,
    required this.closesAt,
    required this.membershipRequired,
    required this.categories,
    this.targetDistanceM,
    this.timeCapSeconds,
  });

  final String id;
  final String name;
  final String sport;
  final String proofType;
  final ChallengeMetric metric;
  final RankDirection rankDirection;
  final DateTime opensAt;
  final DateTime closesAt;
  final bool membershipRequired;
  final List<String> categories;
  final double? targetDistanceM;
  final int? timeCapSeconds;

  factory Challenge.fromJson(Map<String, dynamic> json) {
    return Challenge(
      id: json['id'] as String,
      name: json['name'] as String,
      sport: json['sport'] as String,
      proofType: json['proof_type'] as String,
      metric: ChallengeMetric.fromJson(json['metric'] as String),
      rankDirection: RankDirection.fromJson(json['rank_direction'] as String),
      opensAt: DateTime.parse(json['opens_at'] as String).toUtc(),
      closesAt: DateTime.parse(json['closes_at'] as String).toUtc(),
      membershipRequired: json['membership_required'] as bool,
      categories: (json['categories'] as List<dynamic>).cast<String>(),
      targetDistanceM: (json['target_distance_m'] as num?)?.toDouble(),
      timeCapSeconds: json['time_cap_seconds'] as int?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sport,
    proofType,
    metric,
    rankDirection,
    opensAt,
    closesAt,
    membershipRequired,
    categories,
    targetDistanceM,
    timeCapSeconds,
  ];
}
