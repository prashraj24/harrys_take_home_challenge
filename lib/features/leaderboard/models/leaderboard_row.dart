import 'package:equatable/equatable.dart';

import 'athlete.dart';

enum LeaderboardRowKind { ranked, pending, localVerified }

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

final class IntegrityIssue extends Equatable {
  const IntegrityIssue({
    required this.type,
    required this.message,
    required this.entryIds,
  });

  final IntegrityIssueType type;
  final String message;
  final List<String> entryIds;

  @override
  List<Object?> get props => [type, message, entryIds];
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
