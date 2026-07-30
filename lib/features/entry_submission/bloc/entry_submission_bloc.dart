import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/queue/pending_entry.dart';
import '../../../core/utils/formatters/value_formatters.dart';
import '../repository/entry_submission_repository.dart';
import 'entry_submission_events.dart';
import 'entry_submission_state.dart';

class EntrySubmissionBloc
    extends Bloc<EntrySubmissionEvent, EntrySubmissionState> {
  EntrySubmissionBloc({
    required EntrySubmissionRepository repository,
    required String challengeId,
    required bool isElapsedTime,
  }) : _repository = repository,
       super(
         EntrySubmissionFormState(
           challengeId: challengeId,
           isElapsedTime: isElapsedTime,
           valueText: '',
           queue: const [],
           simulateOffline: repository.isOffline,
           simulateFailure: repository.failureRate >= 0.5,
         ),
       ) {
    on<EntrySubmissionStarted>(_onStarted);
    on<EntrySubmissionValueChanged>(_onValueChanged);
    on<EntrySubmissionProofPicked>(_onProofPicked);
    on<EntrySubmissionFormSubmitted>(_onSubmitted);
    on<EntrySubmissionRetryRequested>(_onRetry);
    on<EntrySubmissionSimulateOfflineToggled>(_onOfflineToggled);
    on<EntrySubmissionSimulateFailureToggled>(_onFailureToggled);
    on<EntrySubmissionQueueUpdated>(_onQueueUpdated);

    _queueSub = _repository.watchQueue().listen((_) {
      add(const EntrySubmissionQueueUpdated());
    });
  }

  final EntrySubmissionRepository _repository;
  StreamSubscription<List<PendingEntry>>? _queueSub;

  Future<void> _onStarted(
    EntrySubmissionStarted event,
    Emitter<EntrySubmissionState> emit,
  ) async {
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    final queue = await _repository.readQueue();
    emit(current.copyWith(queue: queue, clearFeedback: true));
  }

  void _onValueChanged(
    EntrySubmissionValueChanged event,
    Emitter<EntrySubmissionState> emit,
  ) {
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(
      current.copyWith(
        valueText: event.value,
        clearValidation: true,
        clearFeedback: true,
      ),
    );
  }

  void _onProofPicked(
    EntrySubmissionProofPicked event,
    Emitter<EntrySubmissionState> emit,
  ) {
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(
      current.copyWith(
        proofPath: event.path,
        clearValidation: true,
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onSubmitted(
    EntrySubmissionFormSubmitted event,
    Emitter<EntrySubmissionState> emit,
  ) async {
    final current = state;
    if (current is! EntrySubmissionFormState) return;

    final parsed = current.isElapsedTime
        ? parseTimeToSeconds(current.valueText)
        : parseReps(current.valueText);

    if (parsed == null) {
      emit(
        current.copyWith(
          validationError: current.isElapsedTime
              ? AppStrings.valueInvalidTime
              : AppStrings.valueInvalidReps,
        ),
      );
      return;
    }
    if (current.proofPath == null || current.proofPath!.isEmpty) {
      emit(current.copyWith(validationError: AppStrings.proofRequired));
      return;
    }

    await _repository.enqueue(
      challengeId: current.challengeId,
      value: parsed,
      unit: current.isElapsedTime ? 'seconds' : 'reps',
      proofPath: current.proofPath!,
    );

    final queue = await _repository.readQueue();
    emit(
      current.copyWith(
        valueText: '',
        clearProof: true,
        clearValidation: true,
        feedbackMessage: AppStrings.submissionQueuedFeedback,
        queue: queue,
      ),
    );
  }

  Future<void> _onRetry(
    EntrySubmissionRetryRequested event,
    Emitter<EntrySubmissionState> emit,
  ) async {
    await _repository.retryManually(event.entryId);
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(current.copyWith(queue: await _repository.readQueue()));
  }

  void _onOfflineToggled(
    EntrySubmissionSimulateOfflineToggled event,
    Emitter<EntrySubmissionState> emit,
  ) {
    _repository.isOffline = event.enabled;
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(current.copyWith(simulateOffline: event.enabled));
  }

  void _onFailureToggled(
    EntrySubmissionSimulateFailureToggled event,
    Emitter<EntrySubmissionState> emit,
  ) {
    _repository.failureRate = event.enabled ? 0.5 : 0;
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(current.copyWith(simulateFailure: event.enabled));
  }

  Future<void> _onQueueUpdated(
    EntrySubmissionQueueUpdated event,
    Emitter<EntrySubmissionState> emit,
  ) async {
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    emit(current.copyWith(queue: await _repository.readQueue()));
  }

  @override
  Future<void> close() async {
    await _queueSub?.cancel();
    return super.close();
  }
}
