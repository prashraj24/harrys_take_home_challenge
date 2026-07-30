import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/widgets/primary_button.dart';
import '../bloc/leaderboard_bloc.dart';
import '../bloc/leaderboard_events.dart';
import '../bloc/leaderboard_state.dart';
import 'widgets/leaderboard_body.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
          builder: (context, state) {
            return switch (state) {
              LeaderboardLoading() => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              LeaderboardError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.spacingXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppDimens.spacingLg),
                      PrimaryButton(
                        label: AppStrings.retry,
                        onPressed: () => context.read<LeaderboardBloc>().add(
                          const LeaderboardRefreshRequested(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              LeaderboardLoaded() => LeaderboardBody(state: state),
            };
          },
        ),
      ),
    );
  }
}
