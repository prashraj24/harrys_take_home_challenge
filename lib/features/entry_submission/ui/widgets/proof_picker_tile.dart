import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';

class ProofPickerTile extends StatelessWidget {
  const ProofPickerTile({
    required this.proofPath,
    required this.onPicked,
    super.key,
  });

  final String? proofPath;
  final ValueChanged<String> onPicked;

  Future<void> _pick(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null) {
      onPicked(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = proofPath != null && proofPath!.isNotEmpty;
    final fileName = hasFile ? proofPath!.split('/').last : null;

    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.chipInactive),
        ),
        child: Row(
          children: [
            const Icon(Icons.attach_file, color: AppColors.primary),
            const SizedBox(width: AppDimens.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasFile ? AppStrings.changeProof : AppStrings.pickProof,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXs),
                  Text(
                    fileName ?? AppStrings.noProofSelected,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
