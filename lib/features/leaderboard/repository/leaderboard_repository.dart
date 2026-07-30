import '../../../core/api/api_client.dart';
import '../../../core/queue/pending_entry.dart';
import '../../../core/queue/pending_entry_queue.dart';
import '../../../core/queue/submission_status.dart';
import '../models/athlete.dart';
import '../models/challenge.dart';
import '../models/challenge_feed.dart';
import '../models/entry.dart';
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

    final pending = await _pendingQueue.readAll();
    final pendingRows = _pendingRowsForChallenge(
      pending: pending,
      challenge: challenge,
      categoryFilter: categoryFilter,
    );

    final ranked = _mergeLocalVerifiedIntoRanking(
      fixtureRanked: result.ranked,
      pending: pending,
      challenge: challenge,
      categoryFilter: categoryFilter,
    );

    final rankedRows = <LeaderboardRow>[
      for (var i = 0; i < ranked.length; i++)
        LeaderboardRow(
          rank: i + 1,
          athlete: ranked[i].athlete,
          canonicalValue: ranked[i].canonicalValue,
          displayValue: formatCanonicalValue(
            ranked[i].canonicalValue,
            challenge.metric,
          ),
          kind: LeaderboardRowKind.ranked,
          entryId: ranked[i].entry.entryId,
          recordedAt: ranked[i].entry.recordedAt,
        ),
    ];

    return LeaderboardSnapshot(
      rows: [...pendingRows, ...rankedRows],
      integrityIssues: result.integrityIssues,
    );
  }

  List<Challenge> challengesFromFeed(ChallengeFeed feed) => feed.challenges;

  /// Pending / uploading / failed — shown above the ranked board.
  /// Always shown for the selected challenge (not gated by category filter),
  /// so an offline/queued/failed submission stays visible as "my result."
  List<LeaderboardRow> _pendingRowsForChallenge({
    required List<PendingEntry> pending,
    required Challenge challenge,
    required String? categoryFilter,
  }) {
    return [
      for (final entry in pending)
        if (entry.challengeId == challenge.id &&
            entry.status != SubmissionStatus.verified)
          LeaderboardRow(
            athlete: Athlete.local,
            canonicalValue: entry.value,
            displayValue: formatCanonicalValue(entry.value, challenge.metric),
            kind: entry.status == SubmissionStatus.failed
                ? LeaderboardRowKind.failed
                : LeaderboardRowKind.pending,
            entryId: entry.id,
            recordedAt: entry.createdAt,
          ),
    ];
  }

  /// Best locally verified submission is ranked with fixture results (no
  /// special badge) — same best-per-athlete rule as everyone else.
  List<NormalizedEntry> _mergeLocalVerifiedIntoRanking({
    required List<NormalizedEntry> fixtureRanked,
    required List<PendingEntry> pending,
    required Challenge challenge,
    required String? categoryFilter,
  }) {
    if (!_matchesCategory(Athlete.local, categoryFilter)) {
      return fixtureRanked;
    }

    final verified = pending
        .where(
          (e) =>
              e.challengeId == challenge.id &&
              e.status == SubmissionStatus.verified,
        )
        .toList();
    if (verified.isEmpty) return fixtureRanked;

    verified.sort((a, b) {
      final valueCompare = challenge.rankDirection == RankDirection.asc
          ? a.value.compareTo(b.value)
          : b.value.compareTo(a.value);
      if (valueCompare != 0) return valueCompare;
      return a.createdAt.compareTo(b.createdAt);
    });
    final best = verified.first;

    final localNormalized = NormalizedEntry(
      entry: Entry(
        entryId: best.id,
        challengeId: best.challengeId,
        athleteId: Athlete.local.id,
        source: 'local',
        value: best.value,
        unit: best.unit,
        recordedAt: best.createdAt,
        submittedAt: best.createdAt,
        status: EntryStatus.verified,
      ),
      athlete: Athlete.local,
      canonicalValue: best.value,
    );

    return rankEntries(
      dedupeBestPerAthlete(
        [...fixtureRanked, localNormalized],
        challenge.rankDirection,
      ),
      challenge.rankDirection,
    );
  }

  bool _matchesCategory(Athlete athlete, String? categoryFilter) {
    if (categoryFilter == null) return true;
    return athlete.category == categoryFilter;
  }
}
