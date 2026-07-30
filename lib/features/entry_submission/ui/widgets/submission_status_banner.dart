import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/queue/pending_entry.dart';
import '../../../../core/queue/submission_status.dart';
import '../../../../core/utils/widgets/status_badge.dart';

class SubmissionStatusBanner extends StatelessWidget {
  const SubmissionStatusBanner({
    required this.entries,
    required this.onRetry,
    super.key,
  });

  final List<PendingEntry> entries;
  final ValueChanged<String> onRetry;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        for (final entry in entries)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: AppDimens.spacingSm),
            padding: const EdgeInsets.all(AppDimens.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.value} ${entry.unit}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimens.spacingXs),
                      Text(
                        'Attempts: ${entry.attemptCount}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: _label(entry.status),
                  color: _color(entry.status),
                ),
                if (entry.canManualRetry) ...[
                  const SizedBox(width: AppDimens.spacingSm),
                  TextButton(
                    onPressed: () => onRetry(entry.id),
                    child: const Text(AppStrings.retry),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  String _label(SubmissionStatus status) {
    return switch (status) {
      SubmissionStatus.queued => AppStrings.statusQueued,
      SubmissionStatus.uploading => AppStrings.statusUploading,
      SubmissionStatus.failed => AppStrings.statusFailed,
      SubmissionStatus.verified => AppStrings.statusVerified,
    };
  }

  Color _color(SubmissionStatus status) {
    return switch (status) {
      SubmissionStatus.queued => AppColors.pending,
      SubmissionStatus.uploading => AppColors.primary,
      SubmissionStatus.failed => AppColors.error,
      SubmissionStatus.verified => AppColors.success,
    };
  }
}
