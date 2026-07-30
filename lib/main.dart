import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/api/fake_api_client.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/demo/demo_settings_store.dart';
import 'core/queue/hive_pending_entry_queue.dart';
import 'features/entry_submission/repository/entry_submission_repository.dart';
import 'features/leaderboard/bloc/leaderboard_bloc.dart';
import 'features/leaderboard/bloc/leaderboard_events.dart';
import 'features/leaderboard/repository/leaderboard_repository.dart';
import 'features/leaderboard/ui/leaderboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final demoSettings = await HiveDemoSettingsStore.open();
  final apiClient = FakeApiClient(isOffline: demoSettings.isOffline, failureRate: demoSettings.failureRate);
  final pendingQueue = await HivePendingEntryQueue.open();
  final leaderboardRepository = LeaderboardRepository(apiClient: apiClient, pendingQueue: pendingQueue);
  final submissionRepository = EntrySubmissionRepository(
    apiClient: apiClient,
    pendingQueue: pendingQueue,
    demoSettings: demoSettings,
  );
  await submissionRepository.start();

  runApp(HarrysChallengesApp(leaderboardRepository: leaderboardRepository, submissionRepository: submissionRepository));
}

class HarrysChallengesApp extends StatelessWidget {
  const HarrysChallengesApp({required this.leaderboardRepository, required this.submissionRepository, super.key});

  final LeaderboardRepository leaderboardRepository;
  final EntrySubmissionRepository submissionRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: leaderboardRepository),
        RepositoryProvider.value(value: submissionRepository),
      ],
      child: BlocProvider(
        create: (_) =>
            LeaderboardBloc(repository: leaderboardRepository, submissionRepository: submissionRepository)
              ..add(const LeaderboardStarted()),
        child: MaterialApp(
          title: AppStrings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: const ColorScheme.dark(primary: AppColors.primary, surface: AppColors.surface),
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textPrimary,
            ),
            useMaterial3: true,
          ),
          home: const LeaderboardScreen(),
        ),
      ),
    );
  }
}
