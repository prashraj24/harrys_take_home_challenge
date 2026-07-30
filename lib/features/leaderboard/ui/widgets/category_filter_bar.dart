import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    required this.availableCategories,
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final List<String> availableCategories;
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <({String? id, String label})>[
      (id: null, label: AppStrings.categoryAll),
      if (availableCategories.contains('open_male'))
        (id: 'open_male', label: AppStrings.categoryOpenMale),
      if (availableCategories.contains('open_female'))
        (id: 'open_female', label: AppStrings.categoryOpenFemale),
      if (availableCategories.contains('masters_40plus'))
        (id: 'masters_40plus', label: AppStrings.categoryMasters),
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimens.spacingSm),
        itemBuilder: (context, index) {
          final option = options[index];
          final selected = selectedCategory == option.id;
          return FilterChip(
            label: Text(option.label),
            selected: selected,
            onSelected: (_) => onSelected(option.id),
            selectedColor: AppColors.primaryMuted,
            backgroundColor: AppColors.surface,
            labelStyle: TextStyle(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.chipInactive,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
