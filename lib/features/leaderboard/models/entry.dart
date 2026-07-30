import 'package:equatable/equatable.dart';

enum EntryStatus {
  verified,
  flagged,
  pendingReview,
  retracted;

  static EntryStatus fromJson(String value) {
    return switch (value) {
      'verified' => EntryStatus.verified,
      'flagged' => EntryStatus.flagged,
      'pending_review' => EntryStatus.pendingReview,
      'retracted' => EntryStatus.retracted,
      _ => throw FormatException('Unknown entry status: $value'),
    };
  }

  String get wireName => switch (this) {
    EntryStatus.verified => 'verified',
    EntryStatus.flagged => 'flagged',
    EntryStatus.pendingReview => 'pending_review',
    EntryStatus.retracted => 'retracted',
  };
}

final class Entry extends Equatable {
  const Entry({
    required this.entryId,
    required this.challengeId,
    required this.athleteId,
    required this.source,
    required this.value,
    required this.unit,
    required this.recordedAt,
    required this.submittedAt,
    required this.status,
    this.sourceActivityId,
    this.distance,
    this.distanceUnit,
    this.mediaUrl,
    this.flagReason,
  });

  final String entryId;
  final String challengeId;
  final String athleteId;
  final String source;
  final String? sourceActivityId;
  final double value;
  final String unit;
  final double? distance;
  final String? distanceUnit;
  final DateTime recordedAt;
  final DateTime submittedAt;
  final EntryStatus status;
  final String? mediaUrl;
  final String? flagReason;

  factory Entry.fromJson(Map<String, dynamic> json) {
    return Entry(
      entryId: json['entry_id'] as String,
      challengeId: json['challenge_id'] as String,
      athleteId: json['athlete_id'] as String,
      source: json['source'] as String,
      sourceActivityId: json['source_activity_id'] as String?,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      distance: (json['distance'] as num?)?.toDouble(),
      distanceUnit: json['distance_unit'] as String?,
      recordedAt: DateTime.parse(json['recorded_at'] as String).toUtc(),
      submittedAt: DateTime.parse(json['submitted_at'] as String).toUtc(),
      status: EntryStatus.fromJson(json['status'] as String),
      mediaUrl: json['media_url'] as String?,
      flagReason: json['flag_reason'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    entryId,
    challengeId,
    athleteId,
    source,
    sourceActivityId,
    value,
    unit,
    distance,
    distanceUnit,
    recordedAt,
    submittedAt,
    status,
    mediaUrl,
    flagReason,
  ];
}
