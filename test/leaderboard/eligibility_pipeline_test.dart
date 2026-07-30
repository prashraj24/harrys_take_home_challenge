import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:harrys_take_home_challenge/features/leaderboard/models/athlete.dart';
import 'package:harrys_take_home_challenge/features/leaderboard/models/challenge_feed.dart';
import 'package:harrys_take_home_challenge/features/leaderboard/models/entry.dart';
import 'package:harrys_take_home_challenge/features/leaderboard/models/leaderboard_row.dart';
import 'package:harrys_take_home_challenge/features/leaderboard/repository/eligibility_pipeline.dart';

ChallengeFeed loadFixtureFeed() {
  final file = File('lib/source_data/challenge_feed.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return ChallengeFeed.fromJson(json);
}

void main() {
  late ChallengeFeed feed;
  late Map<String, Athlete> athletesById;

  setUp(() {
    feed = loadFixtureFeed();
    athletesById = {for (final a in feed.athletes) a.id: a};
  });

  group('Clock The 3 eligibility', () {
    test('excludes flagged, pending_review, retracted', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      final ids = result.ranked.map((e) => e.entry.entryId).toSet();
      expect(ids.contains('ent_1007'), isFalse); // flagged
      expect(ids.contains('ent_1008'), isFalse); // pending_review
      expect(ids.contains('ent_1009'), isFalse); // retracted
    });

    test('excludes out-of-window recorded_at (Sarah ent_1006)', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      expect(result.ranked.any((e) => e.entry.entryId == 'ent_1006'), isFalse);
    });

    test('excludes duplicate source_activity_id across athletes', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      final ids = result.ranked.map((e) => e.entry.entryId).toSet();
      // Nikki ent_1002 and Lou ent_1005 share strava_88399001
      expect(ids.contains('ent_1002'), isFalse);
      expect(ids.contains('ent_1005'), isFalse);
      expect(result.integrityIssues.any((i) => i.type == IntegrityIssueType.duplicateSourceActivity), isTrue);
      final dupIssue = result.integrityIssues.firstWhere(
        (i) => i.type == IntegrityIssueType.duplicateSourceActivity,
      );
      expect(dupIssue.details.length, 2);
      expect(dupIssue.details.map((d) => d.entryId), containsAll(['ent_1002', 'ent_1005']));
      expect(dupIssue.details.every((d) => d.sourceActivityId == 'strava_88399001'), isTrue);
    });

    test('keeps best per athlete and ranks asc by time', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      // Nikki's best remaining after dup exclusion would be ent_1001 (642)
      // but ent_1002 is excluded due to dup — so only ent_1001 for Nikki if
      // not excluded. ent_1002 excluded; ent_1001 remains.
      expect(result.ranked, isNotEmpty);

      for (var i = 1; i < result.ranked.length; i++) {
        expect(result.ranked[i].canonicalValue >= result.ranked[i - 1].canonicalValue, isTrue);
      }
    });

    test('normalizes minutes and miles (Brad ent_1004)', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      final brad = feed.entries.firstWhere((e) => e.entryId == 'ent_1004');
      expect(normalizeValue(brad), closeTo(11.4 * 60, 0.01));
      expect(normalizeDistanceMeters(brad), closeTo(1.864 * 1609.344, 0.5));
      expect(passesDistanceTolerance(brad, challenge), isTrue);

      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);
      expect(result.ranked.any((e) => e.entry.entryId == 'ent_1004'), isTrue);
    });

    test('null category athlete appears in All, not in open_male', () {
      final challenge = feed.challengeById('chal_clock_the_3')!;
      // Use a synthetic verified in-window entry for Sarah to isolate category.
      final sarahEntry = Entry(
        entryId: 'ent_test_sarah',
        challengeId: challenge.id,
        athleteId: 'ath_005',
        source: 'test',
        value: 700,
        unit: 'seconds',
        distance: 3,
        distanceUnit: 'km',
        recordedAt: DateTime.parse('2026-03-10T06:00:00+11:00').toUtc(),
        submittedAt: DateTime.parse('2026-03-10T06:10:00+11:00').toUtc(),
        status: EntryStatus.verified,
      );

      final allResult = buildEligibleRanking(
        challenge: challenge,
        entries: [...feed.entries, sarahEntry],
        athletesById: athletesById,
      );
      expect(allResult.ranked.any((e) => e.athlete.id == 'ath_005'), isTrue);

      final maleResult = buildEligibleRanking(
        challenge: challenge,
        entries: [...feed.entries, sarahEntry],
        athletesById: athletesById,
        categoryFilter: 'open_male',
      );
      expect(maleResult.ranked.any((e) => e.athlete.id == 'ath_005'), isFalse);
    });
  });

  group('Press Under Pressure eligibility', () {
    test('surfaces membership conflict for non-member Andy', () {
      final challenge = feed.challengeById('chal_press_under_pressure')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      expect(result.ranked.any((e) => e.entry.entryId == 'ent_2002'), isFalse);
      expect(result.integrityIssues.any((i) => i.type == IntegrityIssueType.membershipConflict), isTrue);
    });

    test('excludes Nikki out-of-window recorded_at after closes', () {
      final challenge = feed.challengeById('chal_press_under_pressure')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      expect(result.ranked.any((e) => e.entry.entryId == 'ent_2003'), isFalse);
    });

    test('ranks desc by reps', () {
      final challenge = feed.challengeById('chal_press_under_pressure')!;
      final result = buildEligibleRanking(challenge: challenge, entries: feed.entries, athletesById: athletesById);

      expect(result.ranked, isNotEmpty);
      expect(result.ranked.first.entry.entryId, 'ent_2001');
      expect(result.ranked.first.canonicalValue, 84);
    });
  });
}
