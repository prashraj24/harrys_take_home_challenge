import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/widgets/local_submission_marker.dart';
import '../../../../core/utils/widgets/status_badge.dart';
import '../../models/leaderboard_row.dart';

class LeaderboardRowTile extends StatelessWidget {
  const LeaderboardRowTile({required this.row, super.key});

  final LeaderboardRow row;

  @override
  Widget build(BuildContext context) {
    final initial = row.athlete.displayName.isNotEmpty
        ? row.athlete.displayName[0].toUpperCase()
        : '?';
    final isLocal = LocalSubmissionMarker.isLocalAthleteId(row.athlete.id);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimens.spacingSm),
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: row.isPending
            ? Border.all(color: AppColors.pending.withValues(alpha: 0.6))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              row.rank?.toString() ?? '—',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          CircleAvatar(
            radius: AppDimens.avatarSm / 2,
            backgroundColor: AppColors.primaryMuted,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppDimens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        row.athlete.displayName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isLocal) ...[
                      const SizedBox(width: AppDimens.spacingXs),
                      const LocalSubmissionMarker(),
                    ],
                  ],
                ),
                if (row.kind == LeaderboardRowKind.pending) ...[
                  const SizedBox(height: AppDimens.spacingXs),
                  const StatusBadge(
                    label: AppStrings.yourPendingResult,
                    color: AppColors.pending,
                  ),
                ],
              ],
            ),
          ),
          MetricBadge(label: row.displayValue),
        ],
      ),
    );
  }
}
