import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/queue/submission_status.dart';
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
  })  : _repository = repository,
        super(
          EntrySubmissionFormState(
            challengeId: challengeId,
            isElapsedTime: isElapsedTime,
            valueText: '',
          ),
        ) {
    on<EntrySubmissionStarted>(_onStarted);
    on<EntrySubmissionValueChanged>(_onValueChanged);
    on<EntrySubmissionProofPicked>(_onProofPicked);
    on<EntrySubmissionFormSubmitted>(_onSubmitted);
  }

  final EntrySubmissionRepository _repository;

  void _onStarted(
    EntrySubmissionStarted event,
    Emitter<EntrySubmissionState> emit,
  ) {
    final current = state;
    if (current is! EntrySubmissionFormState) return;
    final draft = _repository.draftFor(event.challengeId);
    if (draft == null) return;
    emit(
      current.copyWith(
        valueText: draft.valueText,
        proofPath: draft.proofPath,
        clearProof: draft.proofPath == null,
        clearValidation: true,
      ),
    );
  }

  void _onValueChanged(
    EntrySubmissionValueChanged event,
    Emitter<EntrySubmissionState> emit,
  ) {
    final current = state;
    if (current is! EntrySubmissionFormState || current.isSubmitting) return;
    final next = current.copyWith(
      valueText: event.value,
      clearValidation: true,
    );
    _repository.saveDraft(
      challengeId: next.challengeId,
      valueText: next.valueText,
      proofPath: next.proofPath,
    );
    emit(next);
  }

  void _onProofPicked(
    EntrySubmissionProofPicked event,
    Emitter<EntrySubmissionState> emit,
  ) {
    final current = state;
    if (current is! EntrySubmissionFormState || current.isSubmitting) return;
    final next = current.copyWith(
      proofPath: event.path,
      clearValidation: true,
    );
    _repository.saveDraft(
      challengeId: next.challengeId,
      valueText: next.valueText,
      proofPath: next.proofPath,
    );
    emit(next);
  }

  Future<void> _onSubmitted(
    EntrySubmissionFormSubmitted event,
    Emitter<EntrySubmissionState> emit,
  ) async {
    final current = state;
    if (current is! EntrySubmissionFormState || current.isSubmitting) return;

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

    emit(current.copyWith(isSubmitting: true, clearValidation: true));

    final result = await _repository.enqueue(
      challengeId: current.challengeId,
      value: parsed,
      unit: current.isElapsedTime ? 'seconds' : 'reps',
      proofPath: current.proofPath!,
    );

    _repository.clearDraft(current.challengeId);

    emit(
      EntrySubmissionAccepted(
        uploadedImmediately: result.status == SubmissionStatus.verified,
      ),
    );
  }
}
