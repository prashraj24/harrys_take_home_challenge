import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/utils/widgets/local_submission_marker.dart';
import '../../models/leaderboard_row.dart';

class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({required this.topRows, super.key});

  final List<LeaderboardRow> topRows;

  @override
  Widget build(BuildContext context) {
    if (topRows.length < 3) return const SizedBox.shrink();

    final first = topRows[0];
    final second = topRows[1];
    final third = topRows[2];

    return Container(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: _PodiumPlace(row: second, place: 2)),
          Expanded(child: _PodiumPlace(row: first, place: 1)),
          Expanded(child: _PodiumPlace(row: third, place: 3)),
        ],
      ),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({required this.row, required this.place});

  final LeaderboardRow row;
  final int place;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (place) {
      1 => AppColors.gold,
      2 => AppColors.silver,
      _ => AppColors.bronze,
    };
    final radius = place == 1 ? AppDimens.avatarXl / 2 : AppDimens.avatarLg / 2;
    final initial = row.athlete.displayName[0].toUpperCase();
    final isLocal = LocalSubmissionMarker.isLocalAthleteId(row.athlete.id);

    return Column(
      children: [
        if (place == 1)
          const Icon(Icons.emoji_events, color: AppColors.gold, size: 22),
        const SizedBox(height: AppDimens.spacingXs),
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 3),
          ),
          child: CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.primaryMuted,
            child: Text(
              initial,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: place == 1 ? 28 : 22,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.spacingSm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                row.athlete.displayName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            if (isLocal) ...[
              const SizedBox(width: AppDimens.spacingXs),
              const LocalSubmissionMarker(),
            ],
          ],
        ),
        const SizedBox(height: AppDimens.spacingXs),
        Text(
          row.displayValue,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
