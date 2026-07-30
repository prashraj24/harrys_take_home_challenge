import 'package:equatable/equatable.dart';

sealed class EntrySubmissionEvent extends Equatable {
  const EntrySubmissionEvent();

  @override
  List<Object?> get props => [];
}

final class EntrySubmissionStarted extends EntrySubmissionEvent {
  const EntrySubmissionStarted({required this.challengeId});

  final String challengeId;

  @override
  List<Object?> get props => [challengeId];
}

final class EntrySubmissionValueChanged extends EntrySubmissionEvent {
  const EntrySubmissionValueChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class EntrySubmissionProofPicked extends EntrySubmissionEvent {
  const EntrySubmissionProofPicked(this.path);

  final String path;

  @override
  List<Object?> get props => [path];
}

final class EntrySubmissionFormSubmitted extends EntrySubmissionEvent {
  const EntrySubmissionFormSubmitted();
}

final class EntrySubmissionRetryRequested extends EntrySubmissionEvent {
  const EntrySubmissionRetryRequested(this.entryId);

  final String entryId;

  @override
  List<Object?> get props => [entryId];
}

final class EntrySubmissionSimulateOfflineToggled extends EntrySubmissionEvent {
  const EntrySubmissionSimulateOfflineToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class EntrySubmissionSimulateFailureToggled extends EntrySubmissionEvent {
  const EntrySubmissionSimulateFailureToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class EntrySubmissionQueueUpdated extends EntrySubmissionEvent {
  const EntrySubmissionQueueUpdated();
}
