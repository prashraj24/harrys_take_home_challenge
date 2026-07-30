import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/widgets/debug_demo_panel.dart';
import '../../../../core/utils/widgets/primary_button.dart';
import '../../../entry_submission/ui/entry_submission_screen.dart';
import '../../bloc/leaderboard_bloc.dart';
import '../../bloc/leaderboard_events.dart';
import '../../bloc/leaderboard_state.dart';
import '../../models/challenge.dart';
import '../../models/leaderboard_row.dart';
import 'category_filter_bar.dart';
import 'challenge_switcher.dart';
import 'integrity_issues_banner.dart';
import 'leaderboard_podium.dart';
import 'leaderboard_row_tile.dart';

class LeaderboardBody extends StatelessWidget {
  const LeaderboardBody({required this.state, super.key});

  final LeaderboardLoaded state;

  @override
  Widget build(BuildContext context) {
    final ranked = state.snapshot.rows
        .where((r) => r.kind == LeaderboardRowKind.ranked)
        .toList();
    final special = state.snapshot.rows
        .where((r) => r.kind != LeaderboardRowKind.ranked)
        .toList();
    final listRows = ranked.length > 3 ? ranked.sublist(3) : ranked;
    final showPodium = ranked.length >= 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<LeaderboardBloc>().add(
                    const LeaderboardRefreshRequested(),
                  );
            },
            child: ListView(
              padding: const EdgeInsets.all(AppDimens.spacingLg),
              children: [
                const Text(
                  AppStrings.leaderboardTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingSm),
                const Text(
                  AppStrings.disclaimer,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingLg),
                DebugDemoPanel(
                  simulateOffline: state.simulateOffline,
                  simulateFailure: state.simulateFailure,
                  onOfflineChanged: (enabled) => context
                      .read<LeaderboardBloc>()
                      .add(LeaderboardSimulateOfflineToggled(enabled)),
                  onFailureChanged: (enabled) => context
                      .read<LeaderboardBloc>()
                      .add(LeaderboardSimulateFailureToggled(enabled)),
                ),
                const SizedBox(height: AppDimens.spacingLg),
                ChallengeSwitcher(
                  challenges: state.challenges,
                  selectedChallengeId: state.selectedChallengeId,
                  onSelected: (id) => context.read<LeaderboardBloc>().add(
                        LeaderboardChallengeSelected(id),
                      ),
                ),
                const SizedBox(height: AppDimens.spacingMd),
                CategoryFilterBar(
                  availableCategories: state.selectedChallenge.categories,
                  selectedCategory: state.categoryFilter,
                  onSelected: (category) => context.read<LeaderboardBloc>().add(
                        LeaderboardCategoryFilterChanged(category),
                      ),
                ),
                const SizedBox(height: AppDimens.spacingLg),
                IntegrityIssuesBanner(issues: state.snapshot.integrityIssues),
                if (state.snapshot.integrityIssues.isNotEmpty)
                  const SizedBox(height: AppDimens.spacingLg),
                if (special.isNotEmpty) ...[
                  for (final row in special)
                    LeaderboardRowTile(
                      row: row,
                      onRetry: row.isFailed && row.entryId != null
                          ? () => context.read<LeaderboardBloc>().add(
                                LeaderboardRetryRequested(row.entryId!),
                              )
                          : null,
                    ),
                  const SizedBox(height: AppDimens.spacingMd),
                ],
                if (showPodium) ...[
                  LeaderboardPodium(topRows: ranked.take(3).toList()),
                  const SizedBox(height: AppDimens.spacingLg),
                  for (final row in listRows) LeaderboardRowTile(row: row),
                ] else if (ranked.isEmpty && special.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: AppDimens.spacingXl,
                    ),
                    child: Text(
                      AppStrings.emptyLeaderboard,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  for (final row in ranked) LeaderboardRowTile(row: row),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.spacingLg,
            AppDimens.spacingSm,
            AppDimens.spacingLg,
            AppDimens.spacingLg,
          ),
          child: PrimaryButton(
            label: AppStrings.enterChallenge,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EntrySubmissionScreen(
                    challengeId: state.selectedChallengeId,
                    challengeName: state.selectedChallenge.name,
                    isElapsedTime: state.selectedChallenge.metric ==
                        ChallengeMetric.elapsedSeconds,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
