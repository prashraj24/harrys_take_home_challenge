import '../../../core/constants/app_dimens.dart';
import '../models/athlete.dart';
import '../models/challenge.dart';
import '../models/entry.dart';
import '../models/leaderboard_row.dart';

final class NormalizedEntry {
  const NormalizedEntry({
    required this.entry,
    required this.athlete,
    required this.canonicalValue,
  });

  final Entry entry;
  final Athlete athlete;
  final double canonicalValue;
}

final class EligibilityResult {
  const EligibilityResult({
    required this.ranked,
    required this.integrityIssues,
  });

  final List<NormalizedEntry> ranked;
  final List<IntegrityIssue> integrityIssues;
}

/// Ordered, composable eligibility + ranking pipeline.
EligibilityResult buildEligibleRanking({
  required Challenge challenge,
  required List<Entry> entries,
  required Map<String, Athlete> athletesById,
  String? categoryFilter,
}) {
  final challengeEntries = entries
      .where((e) => e.challengeId == challenge.id)
      .toList();

  final integrityIssues = <IntegrityIssue>[];
  final duplicateGroups = _duplicateSourceActivityGroups(challengeEntries);
  if (duplicateGroups.isNotEmpty) {
    final duplicateEntries =
        duplicateGroups.values.expand((group) => group).toList();
    integrityIssues.add(
      IntegrityIssue(
        type: IntegrityIssueType.duplicateSourceActivity,
        message:
            'Duplicate source_activity_id across athletes: ${duplicateGroups.keys.join(', ')}',
        entryIds: duplicateEntries.map((e) => e.entryId).toList(),
        details: [
          for (final entry in duplicateEntries)
            IntegrityIssueDetail(
              entryId: entry.entryId,
              athleteName:
                  athletesById[entry.athleteId]?.displayName ?? entry.athleteId,
              sourceActivityId: entry.sourceActivityId,
            ),
        ],
      ),
    );
  }

  final duplicateIds = {
    for (final group in duplicateGroups.entries)
      group.key: group.value.map((e) => e.entryId).toList(),
  };

  var working = filterByVerifiedStatus(challengeEntries);
  working = filterByTimeWindow(working, challenge);
  working = excludeDuplicateSourceActivities(working, duplicateIds);

  final afterMembership = filterByMembership(
    entries: working,
    challenge: challenge,
    athletesById: athletesById,
  );
  working = afterMembership.eligible;
  integrityIssues.addAll(afterMembership.issues);

  final normalized = <NormalizedEntry>[];
  for (final entry in working) {
    final athlete = athletesById[entry.athleteId];
    if (athlete == null) continue;
    if (!_matchesCategory(athlete, categoryFilter)) continue;

    final canonical = normalizeValue(entry);
    if (canonical == null) continue;
    if (!passesDistanceTolerance(entry, challenge)) continue;

    normalized.add(
      NormalizedEntry(
        entry: entry,
        athlete: athlete,
        canonicalValue: canonical,
      ),
    );
  }

  final deduped = dedupeBestPerAthlete(normalized, challenge.rankDirection);
  final ranked = rankEntries(deduped, challenge.rankDirection);

  return EligibilityResult(ranked: ranked, integrityIssues: integrityIssues);
}

List<Entry> filterByVerifiedStatus(List<Entry> entries) {
  return entries.where((e) => e.status == EntryStatus.verified).toList();
}

List<Entry> filterByTimeWindow(List<Entry> entries, Challenge challenge) {
  return entries.where((entry) {
    final recorded = entry.recordedAt.toUtc();
    return !recorded.isBefore(challenge.opensAt) &&
        !recorded.isAfter(challenge.closesAt);
  }).toList();
}

({List<Entry> eligible, List<IntegrityIssue> issues}) filterByMembership({
  required List<Entry> entries,
  required Challenge challenge,
  required Map<String, Athlete> athletesById,
}) {
  if (!challenge.membershipRequired) {
    return (eligible: entries, issues: const []);
  }

  final eligible = <Entry>[];
  final conflictEntries = <Entry>[];

  for (final entry in entries) {
    final athlete = athletesById[entry.athleteId];
    if (athlete == null) continue;
    if (!athlete.member) {
      conflictEntries.add(entry);
      continue;
    }
    eligible.add(entry);
  }

  final issues = conflictEntries.isEmpty
      ? const <IntegrityIssue>[]
      : [
          IntegrityIssue(
            type: IntegrityIssueType.membershipConflict,
            message:
                'Verified non-member entries excluded from membership-required challenge',
            entryIds: conflictEntries.map((e) => e.entryId).toList(),
            details: [
              for (final entry in conflictEntries)
                IntegrityIssueDetail(
                  entryId: entry.entryId,
                  athleteName: athletesById[entry.athleteId]?.displayName ??
                      entry.athleteId,
                  sourceActivityId: entry.sourceActivityId,
                ),
            ],
          ),
        ];

  return (eligible: eligible, issues: issues);
}

double? normalizeValue(Entry entry) {
  return switch (entry.unit) {
    'seconds' => entry.value,
    'minutes' => entry.value * 60,
    'reps' => entry.value,
    _ => null,
  };
}

double? normalizeDistanceMeters(Entry entry) {
  if (entry.distance == null || entry.distanceUnit == null) return null;
  return switch (entry.distanceUnit) {
    'm' => entry.distance,
    'km' => entry.distance! * AppDimens.metersPerKm,
    'mi' => entry.distance! * AppDimens.metersPerMile,
    _ => null,
  };
}

bool passesDistanceTolerance(Entry entry, Challenge challenge) {
  final target = challenge.targetDistanceM;
  if (target == null) return true;

  final meters = normalizeDistanceMeters(entry);
  if (meters == null) return false;

  final tolerance = target * AppDimens.distanceToleranceFraction;
  return (meters - target).abs() <= tolerance;
}

List<NormalizedEntry> dedupeBestPerAthlete(
  List<NormalizedEntry> entries,
  RankDirection direction,
) {
  final bestByAthlete = <String, NormalizedEntry>{};
  for (final entry in entries) {
    final existing = bestByAthlete[entry.athlete.id];
    if (existing == null || _isBetter(entry, existing, direction)) {
      bestByAthlete[entry.athlete.id] = entry;
    }
  }
  return bestByAthlete.values.toList();
}

List<NormalizedEntry> rankEntries(
  List<NormalizedEntry> entries,
  RankDirection direction,
) {
  final sorted = [...entries]
    ..sort((a, b) {
      final valueCompare = direction == RankDirection.asc
          ? a.canonicalValue.compareTo(b.canonicalValue)
          : b.canonicalValue.compareTo(a.canonicalValue);
      if (valueCompare != 0) return valueCompare;
      return a.entry.recordedAt.compareTo(b.entry.recordedAt);
    });
  return sorted;
}

Map<String, List<Entry>> _duplicateSourceActivityGroups(List<Entry> entries) {
  final byActivity = <String, List<Entry>>{};
  for (final entry in entries) {
    final activityId = entry.sourceActivityId;
    if (activityId == null) continue;
    byActivity.putIfAbsent(activityId, () => []).add(entry);
  }

  final duplicates = <String, List<Entry>>{};
  for (final entry in byActivity.entries) {
    final athleteIds = entry.value.map((e) => e.athleteId).toSet();
    if (athleteIds.length > 1) {
      duplicates[entry.key] = entry.value;
    }
  }
  return duplicates;
}

List<Entry> excludeDuplicateSourceActivities(
  List<Entry> entries,
  Map<String, List<String>> duplicateIds,
) {
  if (duplicateIds.isEmpty) return entries;
  final excluded = duplicateIds.values.expand((ids) => ids).toSet();
  return entries.where((e) => !excluded.contains(e.entryId)).toList();
}

bool _matchesCategory(Athlete athlete, String? categoryFilter) {
  if (categoryFilter == null) return true;
  return athlete.category == categoryFilter;
}

bool _isBetter(
  NormalizedEntry candidate,
  NormalizedEntry incumbent,
  RankDirection direction,
) {
  if (candidate.canonicalValue != incumbent.canonicalValue) {
    return direction == RankDirection.asc
        ? candidate.canonicalValue < incumbent.canonicalValue
        : candidate.canonicalValue > incumbent.canonicalValue;
  }
  return candidate.entry.recordedAt.isBefore(incumbent.entry.recordedAt);
}
