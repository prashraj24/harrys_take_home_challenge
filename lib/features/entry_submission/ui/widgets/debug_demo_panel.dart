import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';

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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.debugPanel,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.chipInactive),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.debugPanelTitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              AppStrings.simulateOffline,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
            value: simulateOffline,
            activeColor: AppColors.primary,
            onChanged: onOfflineChanged,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              AppStrings.simulateFailure,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
            ),
            value: simulateFailure,
            activeColor: AppColors.primary,
            onChanged: onFailureChanged,
          ),
        ],
      ),
    );
  }
}
