import 'package:equatable/equatable.dart';

import 'submission_status.dart';

/// Shared queue item — lives in core so leaderboard and entry_submission can
/// both depend on it without cross-feature model imports.
final class PendingEntry extends Equatable {
  const PendingEntry({
    required this.id,
    required this.challengeId,
    required this.value,
    required this.unit,
    required this.proofPath,
    required this.createdAt,
    required this.attemptCount,
    required this.status,
    this.lastAttemptAt,
    this.nextAttemptAt,
  });

  final String id;
  final String challengeId;
  final double value;
  final String unit;
  final String proofPath;
  final DateTime createdAt;
  final int attemptCount;
  final SubmissionStatus status;
  final DateTime? lastAttemptAt;
  final DateTime? nextAttemptAt;

  bool get isTerminalVerified => status == SubmissionStatus.verified;
  bool get needsProcessing =>
      status == SubmissionStatus.queued || status == SubmissionStatus.uploading;
  bool get canManualRetry => status == SubmissionStatus.failed;

  PendingEntry copyWith({
    String? id,
    String? challengeId,
    double? value,
    String? unit,
    String? proofPath,
    DateTime? createdAt,
    int? attemptCount,
    SubmissionStatus? status,
    DateTime? lastAttemptAt,
    DateTime? nextAttemptAt,
    bool clearNextAttemptAt = false,
  }) {
    return PendingEntry(
      id: id ?? this.id,
      challengeId: challengeId ?? this.challengeId,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      proofPath: proofPath ?? this.proofPath,
      createdAt: createdAt ?? this.createdAt,
      attemptCount: attemptCount ?? this.attemptCount,
      status: status ?? this.status,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      nextAttemptAt: clearNextAttemptAt
          ? null
          : (nextAttemptAt ?? this.nextAttemptAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'challengeId': challengeId,
      'value': value,
      'unit': unit,
      'proofPath': proofPath,
      'createdAt': createdAt.toIso8601String(),
      'attemptCount': attemptCount,
      'status': status.name,
      'lastAttemptAt': lastAttemptAt?.toIso8601String(),
      'nextAttemptAt': nextAttemptAt?.toIso8601String(),
    };
  }

  factory PendingEntry.fromJson(Map<String, dynamic> json) {
    return PendingEntry(
      id: json['id'] as String,
      challengeId: json['challengeId'] as String,
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      proofPath: json['proofPath'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      attemptCount: json['attemptCount'] as int,
      status: SubmissionStatus.fromWire(json['status'] as String),
      lastAttemptAt: json['lastAttemptAt'] == null
          ? null
          : DateTime.parse(json['lastAttemptAt'] as String).toUtc(),
      nextAttemptAt: json['nextAttemptAt'] == null
          ? null
          : DateTime.parse(json['nextAttemptAt'] as String).toUtc(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    challengeId,
    value,
    unit,
    proofPath,
    createdAt,
    attemptCount,
    status,
    lastAttemptAt,
    nextAttemptAt,
  ];
}
