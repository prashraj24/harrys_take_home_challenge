import 'package:equatable/equatable.dart';

import 'athlete.dart';
import 'challenge.dart';
import 'entry.dart';

final class ChallengeFeed extends Equatable {
  const ChallengeFeed({
    required this.generatedAt,
    required this.serverTime,
    required this.challenges,
    required this.athletes,
    required this.entries,
  });

  final DateTime generatedAt;
  final DateTime serverTime;
  final List<Challenge> challenges;
  final List<Athlete> athletes;
  final List<Entry> entries;

  factory ChallengeFeed.fromJson(Map<String, dynamic> json) {
    return ChallengeFeed(
      generatedAt: DateTime.parse(json['generated_at'] as String).toUtc(),
      serverTime: DateTime.parse(json['server_time'] as String).toUtc(),
      challenges: (json['challenges'] as List<dynamic>)
          .map((e) => Challenge.fromJson(e as Map<String, dynamic>))
          .toList(),
      athletes: (json['athletes'] as List<dynamic>)
          .map((e) => Athlete.fromJson(e as Map<String, dynamic>))
          .toList(),
      entries: (json['entries'] as List<dynamic>)
          .map((e) => Entry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Athlete? athleteById(String id) {
    for (final athlete in athletes) {
      if (athlete.id == id) return athlete;
    }
    return null;
  }

  Challenge? challengeById(String id) {
    for (final challenge in challenges) {
      if (challenge.id == id) return challenge;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    generatedAt,
    serverTime,
    challenges,
    athletes,
    entries,
  ];
}
