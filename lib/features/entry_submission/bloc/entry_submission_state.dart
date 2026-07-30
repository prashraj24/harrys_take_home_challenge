import 'package:equatable/equatable.dart';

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
    this.proofPath,
    this.validationError,
    this.isSubmitting = false,
  });

  final String challengeId;
  final bool isElapsedTime;
  final String valueText;
  final String? proofPath;
  final String? validationError;
  final bool isSubmitting;

  EntrySubmissionFormState copyWith({
    String? challengeId,
    bool? isElapsedTime,
    String? valueText,
    String? proofPath,
    String? validationError,
    bool? isSubmitting,
    bool clearProof = false,
    bool clearValidation = false,
  }) {
    return EntrySubmissionFormState(
      challengeId: challengeId ?? this.challengeId,
      isElapsedTime: isElapsedTime ?? this.isElapsedTime,
      valueText: valueText ?? this.valueText,
      proofPath: clearProof ? null : (proofPath ?? this.proofPath),
      validationError: clearValidation
          ? null
          : (validationError ?? this.validationError),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [
        challengeId,
        isElapsedTime,
        valueText,
        proofPath,
        validationError,
        isSubmitting,
      ];
}

final class EntrySubmissionAccepted extends EntrySubmissionState {
  const EntrySubmissionAccepted({required this.uploadedImmediately});

  /// True when the stub accepted the upload on the first attempt.
  final bool uploadedImmediately;

  @override
  List<Object?> get props => [uploadedImmediately];
}
