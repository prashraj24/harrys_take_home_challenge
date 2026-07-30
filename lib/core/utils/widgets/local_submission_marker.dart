import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';

/// Orange marker shown next to the local athlete's name on the leaderboard.
class LocalSubmissionMarker extends StatelessWidget {
  const LocalSubmissionMarker({super.key, this.size = AppDimens.iconSm});

  final double size;

  static bool isLocalAthleteId(String athleteId) =>
      athleteId == AppStrings.localAthleteId;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.smartphone,
      color: AppColors.warning,
      size: size,
    );
  }
}
