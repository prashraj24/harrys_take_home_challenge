import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.enabled = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onPressed != null && !isLoading;
    return SizedBox(
      width: double.infinity,
      height: AppDimens.buttonHeight,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled || isLoading
              ? AppColors.primary
              : AppColors.chipInactive,
          foregroundColor: isEnabled || isLoading
              ? AppColors.textPrimary
              : AppColors.textDisabled,
          disabledBackgroundColor: isLoading
              ? AppColors.primary
              : AppColors.chipInactive,
          disabledForegroundColor: isLoading
              ? AppColors.textPrimary
              : AppColors.textDisabled,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSm),
                  Text(label),
                ],
              )
            : Text(label),
      ),
    );
  }
}
