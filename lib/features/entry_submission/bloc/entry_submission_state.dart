import 'package:equatable/equatable.dart';

import '../../../core/queue/pending_entry.dart';
import '../../../core/queue/submission_status.dart';

sealed class EntrySubmissionState extends Equatable {
  const EntrySubmissionState();

  @override
  List<Object?> get props => [];
}

final class EntrySubmissionFormState extends EntrySubmissionState {
  const EntrySubmissionFormState({
    required this.challengeId,
    required this.isElapsedTime,
    required this.valueText,
    required this.queue,
    required this.simulateOffline,
    required this.simulateFailure,
    this.proofPath,
    this.validationError,
    this.feedbackMessage,
  });

  final String challengeId;
  final bool isElapsedTime;
  final String valueText;
  final String? proofPath;
  final String? validationError;
  final String? feedbackMessage;
  final List<PendingEntry> queue;
  final bool simulateOffline;
  final bool simulateFailure;

  /// In-flight / failed items for this challenge — verified ones belong on
  /// the leaderboard, not the submit screen.
  List<PendingEntry> get challengeQueue => queue
      .where(
        (e) =>
            e.challengeId == challengeId &&
            e.status != SubmissionStatus.verified,
      )
      .toList();

  EntrySubmissionFormState copyWith({
    String? challengeId,
    bool? isElapsedTime,
    String? valueText,
    String? proofPath,
    String? validationError,
    String? feedbackMessage,
    List<PendingEntry>? queue,
    bool? simulateOffline,
    bool? simulateFailure,
    bool clearProof = false,
    bool clearValidation = false,
    bool clearFeedback = false,
  }) {
    return EntrySubmissionFormState(
      challengeId: challengeId ?? this.challengeId,
      isElapsedTime: isElapsedTime ?? this.isElapsedTime,
      valueText: valueText ?? this.valueText,
      proofPath: clearProof ? null : (proofPath ?? this.proofPath),
      validationError: clearValidation
          ? null
          : (validationError ?? this.validationError),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      queue: queue ?? this.queue,
      simulateOffline: simulateOffline ?? this.simulateOffline,
      simulateFailure: simulateFailure ?? this.simulateFailure,
    );
  }

  @override
  List<Object?> get props => [
    challengeId,
    isElapsedTime,
    valueText,
    proofPath,
    validationError,
    feedbackMessage,
    queue,
    simulateOffline,
    simulateFailure,
  ];
}

final class EntrySubmissionAccepted extends EntrySubmissionState {
  const EntrySubmissionAccepted();
}
