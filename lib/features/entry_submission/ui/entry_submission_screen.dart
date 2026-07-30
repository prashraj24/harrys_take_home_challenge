import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_durations.dart';
import '../../../core/constants/app_strings.dart';
import '../../leaderboard/bloc/leaderboard_bloc.dart';
import '../../leaderboard/bloc/leaderboard_events.dart';
import '../bloc/entry_submission_bloc.dart';
import '../bloc/entry_submission_events.dart';
import '../bloc/entry_submission_state.dart';
import '../repository/entry_submission_repository.dart';
import 'widgets/entry_submission_form_body.dart';

class EntrySubmissionScreen extends StatelessWidget {
  const EntrySubmissionScreen({
    required this.challengeId,
    required this.challengeName,
    required this.isElapsedTime,
    super.key,
  });

  final String challengeId;
  final String challengeName;
  final bool isElapsedTime;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EntrySubmissionBloc(
        repository: context.read<EntrySubmissionRepository>(),
        challengeId: challengeId,
        isElapsedTime: isElapsedTime,
      )..add(EntrySubmissionStarted(challengeId: challengeId)),
      child: BlocListener<EntrySubmissionBloc, EntrySubmissionState>(
        listener: (context, state) {
          if (state is EntrySubmissionAccepted) {
            final messenger = ScaffoldMessenger.of(context);
            final message = state.uploadedImmediately
                ? AppStrings.submissionSuccessFeedback
                : AppStrings.submissionQueuedFeedback;
            // Force leaderboard to re-merge the queue after submit.
            context.read<LeaderboardBloc>().add(
                  const LeaderboardQueueUpdated(),
                );
            Navigator.of(context).pop();
            messenger.showSnackBar(
              SnackBar(
                content: Text(message),
                duration: AppDurations.snackBar,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            title: Text(challengeName),
            elevation: 0,
          ),
          body: SafeArea(
            child: BlocBuilder<EntrySubmissionBloc, EntrySubmissionState>(
              buildWhen: (previous, current) =>
                  current is! EntrySubmissionAccepted,
              builder: (context, state) {
                if (state is! EntrySubmissionFormState) {
                  return const SizedBox.shrink();
                }
                return EntrySubmissionFormBody(state: state);
              },
            ),
          ),
        ),
      ),
    );
  }
}
