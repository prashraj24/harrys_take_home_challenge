import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';

class DebugDemoPanel extends StatelessWidget {
  const DebugDemoPanel({
    required this.simulateOffline,
    required this.simulateFailure,
    required this.onOfflineChanged,
    required this.onFailureChanged,
    super.key,
  });

  final bool simulateOffline;
  final bool simulateFailure;
  final ValueChanged<bool> onOfflineChanged;
  final ValueChanged<bool> onFailureChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          AppStrings.debugPanelTitle,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        FilterChip(
          label: const Text(AppStrings.debugOfflineShort),
          selected: simulateOffline,
          onSelected: onOfflineChanged,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingXs),
          labelPadding:
              const EdgeInsets.symmetric(horizontal: AppDimens.spacingSm),
          labelStyle: TextStyle(
            color: simulateOffline
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          selectedColor: AppColors.primaryMuted,
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color: simulateOffline ? AppColors.primary : AppColors.chipInactive,
          ),
        ),
        const SizedBox(width: AppDimens.spacingSm),
        FilterChip(
          label: const Text(AppStrings.debugFlakyShort),
          selected: simulateFailure,
          onSelected: onFailureChanged,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.spacingXs),
          labelPadding:
              const EdgeInsets.symmetric(horizontal: AppDimens.spacingSm),
          labelStyle: TextStyle(
            color: simulateFailure
                ? AppColors.textPrimary
                : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          selectedColor: AppColors.primaryMuted,
          backgroundColor: AppColors.surface,
          side: BorderSide(
            color: simulateFailure ? AppColors.primary : AppColors.chipInactive,
          ),
        ),
      ],
    );
  }
}
