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
  });

  final List<Challenge> challenges;
  final String selectedChallengeId;
  final String? categoryFilter;
  final LeaderboardSnapshot snapshot;

  Challenge get selectedChallenge =>
      challenges.firstWhere((c) => c.id == selectedChallengeId);

  LeaderboardLoaded copyWith({
    List<Challenge>? challenges,
    String? selectedChallengeId,
    String? categoryFilter,
    LeaderboardSnapshot? snapshot,
    bool clearCategoryFilter = false,
  }) {
    return LeaderboardLoaded(
      challenges: challenges ?? this.challenges,
      selectedChallengeId: selectedChallengeId ?? this.selectedChallengeId,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      snapshot: snapshot ?? this.snapshot,
    );
  }

  @override
  List<Object?> get props => [
    challenges,
    selectedChallengeId,
    categoryFilter,
    snapshot,
  ];
}

final class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
