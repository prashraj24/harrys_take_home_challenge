import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../models/challenge.dart';

class ChallengeSwitcher extends StatelessWidget {
  const ChallengeSwitcher({
    required this.challenges,
    required this.selectedChallengeId,
    required this.onSelected,
    super.key,
  });

  final List<Challenge> challenges;
  final String selectedChallengeId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: challenges.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimens.spacingSm),
        itemBuilder: (context, index) {
          final challenge = challenges[index];
          final selected = challenge.id == selectedChallengeId;
          return ChoiceChip(
            label: Text(challenge.name),
            selected: selected,
            onSelected: (_) => onSelected(challenge.id),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.chipInactive,
            labelStyle: TextStyle(
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide.none,
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
