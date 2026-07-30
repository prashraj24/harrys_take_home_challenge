import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/queue/pending_entry.dart';
import '../repository/leaderboard_repository.dart';
import 'leaderboard_events.dart';
import 'leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  LeaderboardBloc({required LeaderboardRepository repository})
    : _repository = repository,
      super(const LeaderboardLoading()) {
    on<LeaderboardStarted>(_onStarted);
    on<LeaderboardChallengeSelected>(_onChallengeSelected);
    on<LeaderboardCategoryFilterChanged>(_onCategoryChanged);
    on<LeaderboardRefreshRequested>(_onRefresh);
    on<LeaderboardQueueUpdated>(_onQueueUpdated);

    _queueSub = _repository.watchPendingEntries().listen((_) {
      add(const LeaderboardQueueUpdated());
    });
  }

  final LeaderboardRepository _repository;
  StreamSubscription<List<PendingEntry>>? _queueSub;

  String? _challengeId;
  String? _categoryFilter;

  Future<void> _onStarted(
    LeaderboardStarted event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(const LeaderboardLoading());
    try {
      final feed = await _repository.loadFeed();
      _challengeId = feed.challenges.first.id;
      _categoryFilter = null;
      await _emitLoaded(emit, forceRefresh: false);
    } on AppException catch (error) {
      emit(LeaderboardError(error.message));
    } catch (_) {
      emit(const LeaderboardError(AppStrings.errorLoadFeed));
    }
  }

  Future<void> _onChallengeSelected(
    LeaderboardChallengeSelected event,
    Emitter<LeaderboardState> emit,
  ) async {
    _challengeId = event.challengeId;
    _categoryFilter = null;
    await _emitLoaded(emit);
  }

  Future<void> _onCategoryChanged(
    LeaderboardCategoryFilterChanged event,
    Emitter<LeaderboardState> emit,
  ) async {
    _categoryFilter = event.category;
    await _emitLoaded(emit);
  }

  Future<void> _onRefresh(
    LeaderboardRefreshRequested event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      await _repository.loadFeed(forceRefresh: true);
      await _emitLoaded(emit);
    } on AppException catch (error) {
      emit(LeaderboardError(error.message));
    } catch (_) {
      emit(const LeaderboardError(AppStrings.errorLoadFeed));
    }
  }

  Future<void> _onQueueUpdated(
    LeaderboardQueueUpdated event,
    Emitter<LeaderboardState> emit,
  ) async {
    if (_challengeId == null) return;
    await _emitLoaded(emit);
  }

  Future<void> _emitLoaded(
    Emitter<LeaderboardState> emit, {
    bool forceRefresh = false,
  }) async {
    try {
      final feed = await _repository.loadFeed(forceRefresh: forceRefresh);
      final challengeId = _challengeId ?? feed.challenges.first.id;
      final snapshot = await _repository.getLeaderboard(
        challengeId: challengeId,
        categoryFilter: _categoryFilter,
      );
      emit(
        LeaderboardLoaded(
          challenges: feed.challenges,
          selectedChallengeId: challengeId,
          categoryFilter: _categoryFilter,
          snapshot: snapshot,
        ),
      );
    } on AppException catch (error) {
      emit(LeaderboardError(error.message));
    } catch (_) {
      emit(const LeaderboardError(AppStrings.errorLoadFeed));
    }
  }

  @override
  Future<void> close() async {
    await _queueSub?.cancel();
    return super.close();
  }
}
