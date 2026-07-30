import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/widgets/primary_button.dart';
import '../../bloc/entry_submission_bloc.dart';
import '../../bloc/entry_submission_events.dart';
import '../../bloc/entry_submission_state.dart';
import 'proof_picker_tile.dart';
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
                onChanged: state.isSubmitting
                    ? null
                    : (value) => context.read<EntrySubmissionBloc>().add(
                          EntrySubmissionValueChanged(value),
                        ),
              ),
              if (state.validationError != null &&
                  state.validationError != AppStrings.proofRequired) ...[
                const SizedBox(height: AppDimens.spacingSm),
                Text(
                  state.validationError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppDimens.spacingLg),
              ProofPickerTile(
                proofPath: state.proofPath,
                onPicked: state.isSubmitting
                    ? null
                    : (path) => context.read<EntrySubmissionBloc>().add(
                          EntrySubmissionProofPicked(path),
                        ),
              ),
              if (state.validationError == AppStrings.proofRequired) ...[
                const SizedBox(height: AppDimens.spacingSm),
                const Text(
                  AppStrings.proofRequired,
                  style: TextStyle(color: AppColors.error),
                ),
              ],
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
            label: state.isSubmitting
                ? AppStrings.submitting
                : AppStrings.submit,
            isLoading: state.isSubmitting,
            onPressed: state.isSubmitting
                ? null
                : () => context.read<EntrySubmissionBloc>().add(
                      const EntrySubmissionFormSubmitted(),
                    ),
          ),
        ),
      ],
    );
  }
}
