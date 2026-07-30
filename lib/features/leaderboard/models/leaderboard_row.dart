import 'package:equatable/equatable.dart';

import 'athlete.dart';

enum LeaderboardRowKind { ranked, pending, failed, localVerified }

final class LeaderboardRow extends Equatable {
  const LeaderboardRow({
    required this.athlete,
    required this.canonicalValue,
    required this.displayValue,
    required this.kind,
    this.rank,
    this.entryId,
    this.recordedAt,
  });

  final int? rank;
  final Athlete athlete;
  final double canonicalValue;
  final String displayValue;
  final LeaderboardRowKind kind;
  final String? entryId;
  final DateTime? recordedAt;

  bool get isPending => kind == LeaderboardRowKind.pending;
  bool get isFailed => kind == LeaderboardRowKind.failed;
  bool get isSpecial =>
      kind == LeaderboardRowKind.pending || kind == LeaderboardRowKind.failed;

  @override
  List<Object?> get props => [
    rank,
    athlete,
    canonicalValue,
    displayValue,
    kind,
    entryId,
    recordedAt,
  ];
}

enum IntegrityIssueType { duplicateSourceActivity, membershipConflict }

final class IntegrityIssueDetail extends Equatable {
  const IntegrityIssueDetail({
    required this.entryId,
    required this.athleteName,
    this.sourceActivityId,
  });

  final String entryId;
  final String athleteName;
  final String? sourceActivityId;

  String get displayLine {
    final activity = sourceActivityId;
    if (activity == null || activity.isEmpty) {
      return '$entryId — $athleteName';
    }
    return '$entryId — $athleteName ($activity)';
  }

  @override
  List<Object?> get props => [entryId, athleteName, sourceActivityId];
}

final class IntegrityIssue extends Equatable {
  const IntegrityIssue({
    required this.type,
    required this.message,
    required this.entryIds,
    this.details = const [],
  });

  final IntegrityIssueType type;
  final String message;
  final List<String> entryIds;
  final List<IntegrityIssueDetail> details;

  @override
  List<Object?> get props => [type, message, entryIds, details];
}

final class LeaderboardSnapshot extends Equatable {
  const LeaderboardSnapshot({
    required this.rows,
    required this.integrityIssues,
  });

  final List<LeaderboardRow> rows;
  final List<IntegrityIssue> integrityIssues;

  @override
  List<Object?> get props => [rows, integrityIssues];
}
