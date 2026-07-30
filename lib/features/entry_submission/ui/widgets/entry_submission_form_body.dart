import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/widgets/primary_button.dart';
import '../../bloc/entry_submission_bloc.dart';
import '../../bloc/entry_submission_events.dart';
import '../../bloc/entry_submission_state.dart';
import 'debug_demo_panel.dart';
import 'proof_picker_tile.dart';
import 'submission_status_banner.dart';
import 'value_input_field.dart';

class EntrySubmissionFormBody extends StatelessWidget {
  const EntrySubmissionFormBody({required this.state, super.key});

  final EntrySubmissionFormState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            children: [
              const Text(
                AppStrings.submitTitle,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppDimens.spacingXl),
              Text(
                state.isElapsedTime
                    ? AppStrings.valueLabelTime
                    : AppStrings.valueLabelReps,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimens.spacingSm),
              ValueInputField(
                isElapsedTime: state.isElapsedTime,
                valueText: state.valueText,
                onChanged: (value) => context.read<EntrySubmissionBloc>().add(
                      EntrySubmissionValueChanged(value),
                    ),
              ),
              if (state.validationError != null) ...[
                const SizedBox(height: AppDimens.spacingSm),
                Text(
                  state.validationError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppDimens.spacingLg),
              ProofPickerTile(
                proofPath: state.proofPath,
                onPicked: (path) => context.read<EntrySubmissionBloc>().add(
                      EntrySubmissionProofPicked(path),
                    ),
              ),
              if (state.feedbackMessage != null) ...[
                const SizedBox(height: AppDimens.spacingLg),
                Text(
                  state.feedbackMessage!,
                  style: const TextStyle(color: AppColors.success),
                ),
              ],
              const SizedBox(height: AppDimens.spacingXl),
              SubmissionStatusBanner(
                entries: state.challengeQueue,
                onRetry: (id) => context.read<EntrySubmissionBloc>().add(
                      EntrySubmissionRetryRequested(id),
                    ),
              ),
              const SizedBox(height: AppDimens.spacingLg),
              DebugDemoPanel(
                simulateOffline: state.simulateOffline,
                simulateFailure: state.simulateFailure,
                onOfflineChanged: (enabled) => context
                    .read<EntrySubmissionBloc>()
                    .add(EntrySubmissionSimulateOfflineToggled(enabled)),
                onFailureChanged: (enabled) => context
                    .read<EntrySubmissionBloc>()
                    .add(EntrySubmissionSimulateFailureToggled(enabled)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingLg,
            AppDimens.spacingSm,
            AppDimens.spacingLg,
            AppDimens.spacingLg,
          ),
          child: PrimaryButton(
            label: AppStrings.submit,
            onPressed: () => context.read<EntrySubmissionBloc>().add(
                  const EntrySubmissionFormSubmitted(),
                ),
          ),
        ),
      ],
    );
  }
}
