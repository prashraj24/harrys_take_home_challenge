import 'package:equatable/equatable.dart';

sealed class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();

  @override
  List<Object?> get props => [];
}

final class LeaderboardStarted extends LeaderboardEvent {
  const LeaderboardStarted();
}

final class LeaderboardChallengeSelected extends LeaderboardEvent {
  const LeaderboardChallengeSelected(this.challengeId);

  final String challengeId;

  @override
  List<Object?> get props => [challengeId];
}

final class LeaderboardCategoryFilterChanged extends LeaderboardEvent {
  const LeaderboardCategoryFilterChanged(this.category);

  /// Null means "All".
  final String? category;

  @override
  List<Object?> get props => [category];
}

final class LeaderboardRefreshRequested extends LeaderboardEvent {
  const LeaderboardRefreshRequested();
}

final class LeaderboardQueueUpdated extends LeaderboardEvent {
  const LeaderboardQueueUpdated();
}

final class LeaderboardSimulateOfflineToggled extends LeaderboardEvent {
  const LeaderboardSimulateOfflineToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class LeaderboardSimulateFailureToggled extends LeaderboardEvent {
  const LeaderboardSimulateFailureToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class LeaderboardRetryRequested extends LeaderboardEvent {
  const LeaderboardRetryRequested(this.entryId);

  final String entryId;

  @override
  List<Object?> get props => [entryId];
}
