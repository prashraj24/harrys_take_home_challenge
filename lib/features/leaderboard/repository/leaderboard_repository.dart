import '../../../core/api/api_client.dart';
import '../../../core/queue/pending_entry.dart';
import '../../../core/queue/pending_entry_queue.dart';
import '../../../core/queue/submission_status.dart';
import '../models/athlete.dart';
import '../models/challenge.dart';
import '../models/challenge_feed.dart';
import '../models/leaderboard_row.dart';
import 'eligibility_pipeline.dart';
import 'leaderboard_formatters.dart';

class LeaderboardRepository {
  LeaderboardRepository({
    required ApiClient apiClient,
    required PendingEntryQueue pendingQueue,
  }) : _apiClient = apiClient,
       _pendingQueue = pendingQueue;

  final ApiClient _apiClient;
  final PendingEntryQueue _pendingQueue;

  ChallengeFeed? _cachedFeed;

  Stream<List<PendingEntry>> watchPendingEntries() => _pendingQueue.watch();

  Future<ChallengeFeed> loadFeed({bool forceRefresh = false}) async {
    if (_cachedFeed != null && !forceRefresh) {
      return _cachedFeed!;
    }
    final json = await _apiClient.fetchFeed();
    _cachedFeed = ChallengeFeed.fromJson(json);
    return _cachedFeed!;
  }

  Future<LeaderboardSnapshot> getLeaderboard({
    required String challengeId,
    String? categoryFilter,
  }) async {
    final feed = await loadFeed();
    final challenge = feed.challengeById(challengeId);
    if (challenge == null) {
      throw StateError('Unknown challenge: $challengeId');
    }

    final athletesById = {
      for (final athlete in feed.athletes) athlete.id: athlete,
      Athlete.local.id: Athlete.local,
    };

    final result = buildEligibleRanking(
      challenge: challenge,
      entries: feed.entries,
      athletesById: athletesById,
      categoryFilter: categoryFilter,
    );

    final rankedRows = <LeaderboardRow>[
      for (var i = 0; i < result.ranked.length; i++)
        LeaderboardRow(
          rank: i + 1,
          athlete: result.ranked[i].athlete,
          canonicalValue: result.ranked[i].canonicalValue,
          displayValue: formatCanonicalValue(
            result.ranked[i].canonicalValue,
            challenge.metric,
          ),
          kind: LeaderboardRowKind.ranked,
          entryId: result.ranked[i].entry.entryId,
          recordedAt: result.ranked[i].entry.recordedAt,
        ),
    ];

    final pending = await _pendingQueue.readAll();
    final localRows = _localRowsForChallenge(
      pending: pending,
      challenge: challenge,
      categoryFilter: categoryFilter,
    );

    return LeaderboardSnapshot(
      rows: [...localRows, ...rankedRows],
      integrityIssues: result.integrityIssues,
    );
  }

  List<Challenge> challengesFromFeed(ChallengeFeed feed) => feed.challenges;

  List<LeaderboardRow> _localRowsForChallenge({
    required List<PendingEntry> pending,
    required Challenge challenge,
    required String? categoryFilter,
  }) {
    if (!_matchesCategory(Athlete.local, categoryFilter)) {
      return const [];
    }

    final relevant = pending.where((e) => e.challengeId == challenge.id);
    final rows = <LeaderboardRow>[];

    for (final entry in relevant) {
      if (entry.status == SubmissionStatus.verified) {
        rows.add(
          LeaderboardRow(
            athlete: Athlete.local,
            canonicalValue: entry.value,
            displayValue: formatCanonicalValue(entry.value, challenge.metric),
            kind: LeaderboardRowKind.localVerified,
            entryId: entry.id,
            recordedAt: entry.createdAt,
          ),
        );
      } else if (entry.status != SubmissionStatus.failed) {
        rows.add(
          LeaderboardRow(
            athlete: Athlete.local,
            canonicalValue: entry.value,
            displayValue: formatCanonicalValue(entry.value, challenge.metric),
            kind: LeaderboardRowKind.pending,
            entryId: entry.id,
            recordedAt: entry.createdAt,
          ),
        );
      }
    }

    // Keep only the best local verified / show pending separately.
    final pendingRows = rows
        .where((r) => r.kind == LeaderboardRowKind.pending)
        .toList();
    final verifiedRows = rows
        .where((r) => r.kind == LeaderboardRowKind.localVerified)
        .toList();

    if (verifiedRows.isEmpty) {
      return pendingRows;
    }

    verifiedRows.sort((a, b) {
      final valueCompare = challenge.rankDirection == RankDirection.asc
          ? a.canonicalValue.compareTo(b.canonicalValue)
          : b.canonicalValue.compareTo(a.canonicalValue);
      if (valueCompare != 0) return valueCompare;
      return a.recordedAt!.compareTo(b.recordedAt!);
    });

    return [verifiedRows.first, ...pendingRows];
  }

  bool _matchesCategory(Athlete athlete, String? categoryFilter) {
    if (categoryFilter == null) return true;
    return athlete.category == categoryFilter;
  }
}
