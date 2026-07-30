import 'package:equatable/equatable.dart';

import '../models/challenge.dart';
import '../models/leaderboard_row.dart';

sealed class LeaderboardState extends Equatable {
  const LeaderboardState();

  @override
  List<Object?> get props => [];
}

final class LeaderboardLoading extends LeaderboardState {
  const LeaderboardLoading();
}

final class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded({
    required this.challenges,
    required this.selectedChallengeId,
    required this.categoryFilter,
    required this.snapshot,
    required this.simulateOffline,
    required this.simulateFailure,
  });

  final List<Challenge> challenges;
  final String selectedChallengeId;
  final String? categoryFilter;
  final LeaderboardSnapshot snapshot;
  final bool simulateOffline;
  final bool simulateFailure;

  Challenge get selectedChallenge =>
      challenges.firstWhere((c) => c.id == selectedChallengeId);

  LeaderboardLoaded copyWith({
    List<Challenge>? challenges,
    String? selectedChallengeId,
    String? categoryFilter,
    LeaderboardSnapshot? snapshot,
    bool? simulateOffline,
    bool? simulateFailure,
    bool clearCategoryFilter = false,
  }) {
    return LeaderboardLoaded(
      challenges: challenges ?? this.challenges,
      selectedChallengeId: selectedChallengeId ?? this.selectedChallengeId,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      snapshot: snapshot ?? this.snapshot,
      simulateOffline: simulateOffline ?? this.simulateOffline,
      simulateFailure: simulateFailure ?? this.simulateFailure,
    );
  }

  @override
  List<Object?> get props => [
        challenges,
        selectedChallengeId,
        categoryFilter,
        snapshot,
        simulateOffline,
        simulateFailure,
      ];
}

final class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
