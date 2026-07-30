import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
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
                Text(
                  row.athlete.displayName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (row.kind == LeaderboardRowKind.pending) ...[
                  const SizedBox(height: AppDimens.spacingXs),
                  const StatusBadge(
                    label: AppStrings.yourPendingResult,
                    color: AppColors.pending,
                  ),
                ],
                if (row.kind == LeaderboardRowKind.localVerified) ...[
                  const SizedBox(height: AppDimens.spacingXs),
                  const StatusBadge(
                    label: AppStrings.yourLocalVerified,
                    color: AppColors.success,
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
