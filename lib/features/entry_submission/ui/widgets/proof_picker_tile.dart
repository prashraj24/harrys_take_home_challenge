import 'dart:io';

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
  final ValueChanged<String>? onPicked;

  static const _imageExtensions = {
    '.png',
    '.jpg',
    '.jpeg',
    '.gif',
    '.webp',
    '.bmp',
    '.heic',
    '.heif',
  };

  Future<void> _pick(BuildContext context) async {
    final onPicked = this.onPicked;
    if (onPicked == null) return;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    final path = result?.files.single.path;
    if (path != null) {
      onPicked(path);
    }
  }

  bool _isImagePath(String path) {
    final lower = path.toLowerCase();
    final dot = lower.lastIndexOf('.');
    if (dot < 0) return false;
    return _imageExtensions.contains(lower.substring(dot));
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = proofPath != null && proofPath!.isNotEmpty;
    final fileName = hasFile ? proofPath!.split('/').last : null;
    final showPreview = hasFile && _isImagePath(proofPath!);
    final enabled = onPicked != null;

    return InkWell(
      onTap: enabled ? () => _pick(context) : null,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppDimens.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(color: AppColors.chipInactive),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  showPreview ? Icons.image_outlined : Icons.attach_file,
                  color: AppColors.primary,
                ),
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
            if (showPreview) ...[
              const SizedBox(height: AppDimens.spacingMd),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                child: Image.file(
                  File(proofPath!),
                  height: AppDimens.proofPreviewHeight,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: AppDimens.proofPreviewHeight,
                    width: double.infinity,
                    color: AppColors.chipInactive,
                    alignment: Alignment.center,
                    child: Text(
                      fileName ?? AppStrings.noProofSelected,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
