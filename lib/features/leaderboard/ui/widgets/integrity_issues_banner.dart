import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../models/leaderboard_row.dart';

class IntegrityIssuesBanner extends StatelessWidget {
  const IntegrityIssuesBanner({required this.issues, super.key});

  final List<IntegrityIssue> issues;

  @override
  Widget build(BuildContext context) {
    if (issues.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.integrityBanner,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.warning,
                size: AppDimens.iconSm,
              ),
              SizedBox(width: AppDimens.spacingSm),
              Text(
                AppStrings.integrityTitle,
                style: TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingSm),
          for (final issue in issues) ...[
            Text(
              _labelFor(issue),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXs),
            for (final detail in issue.details)
              Padding(
                padding: const EdgeInsets.only(
                  left: AppDimens.spacingMd,
                  bottom: AppDimens.spacingXs,
                ),
                child: Text(
                  '• ${detail.displayLine}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            const SizedBox(height: AppDimens.spacingSm),
          ],
        ],
      ),
    );
  }

  String _labelFor(IntegrityIssue issue) {
    return switch (issue.type) {
      IntegrityIssueType.duplicateSourceActivity =>
        AppStrings.integrityDuplicateActivity,
      IntegrityIssueType.membershipConflict => AppStrings.integrityMembership,
    };
  }
}
