import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/constants/app_durations.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/queue/pending_entry.dart';
import '../../../core/queue/pending_entry_queue.dart';
import '../../../core/queue/submission_status.dart';

class EntrySubmissionRepository {
  EntrySubmissionRepository({
    required ApiClient apiClient,
    required PendingEntryQueue pendingQueue,
    Uuid? uuid,
  }) : _apiClient = apiClient,
       _pendingQueue = pendingQueue,
       _uuid = uuid ?? const Uuid();

  final ApiClient _apiClient;
  final PendingEntryQueue _pendingQueue;
  final Uuid _uuid;

  Timer? _pollTimer;
  Future<void>? _inFlight;
  bool _wasOffline = false;

  Stream<List<PendingEntry>> watchQueue() => _pendingQueue.watch();

  Future<List<PendingEntry>> readQueue() => _pendingQueue.readAll();

  bool get isOffline => _apiClient.isOffline;

  set isOffline(bool value) {
    final wasOffline = _apiClient.isOffline;
    _apiClient.isOffline = value;
    if (wasOffline && !value) {
      unawaited(processQueue());
    }
  }

  double get failureRate => _apiClient.failureRate;

  set failureRate(double value) => _apiClient.failureRate = value;

  /// Rehydrate and start draining. Call once at app start after Hive is open.
  Future<void> start() async {
    await _pendingQueue.readAll();
    _ensurePolling();
    await processQueue();
  }

  Future<PendingEntry> enqueue({
    required String challengeId,
    required double value,
    required String unit,
    required String proofPath,
  }) async {
    final entry = PendingEntry(
      id: _uuid.v4(),
      challengeId: challengeId,
      value: value,
      unit: unit,
      proofPath: proofPath,
      createdAt: DateTime.now().toUtc(),
      attemptCount: 0,
      status: SubmissionStatus.queued,
    );
    // Persist before any network attempt / UI success reporting.
    await _pendingQueue.upsert(entry);
    _ensurePolling();
    unawaited(processQueue());
    return entry;
  }

  Future<void> retryManually(String entryId) async {
    final existing = await _pendingQueue.getById(entryId);
    if (existing == null || !existing.canManualRetry) return;

    final reset = existing.copyWith(
      status: SubmissionStatus.queued,
      attemptCount: 0,
      clearNextAttemptAt: true,
    );
    await _pendingQueue.upsert(reset);
    _ensurePolling();
    await processQueue();
  }

  Future<void> processQueue() {
    return _inFlight ??= _drainQueue().whenComplete(() {
      _inFlight = null;
    });
  }

  Future<void> _drainQueue() async {
    final entries = await _pendingQueue.readAll();
    final now = DateTime.now().toUtc();

    for (final entry in entries) {
      if (entry.status == SubmissionStatus.verified ||
          entry.status == SubmissionStatus.failed) {
        continue;
      }
      if (entry.nextAttemptAt != null && entry.nextAttemptAt!.isAfter(now)) {
        continue;
      }
      await _attemptUpload(entry);
    }

    final remaining = await _pendingQueue.readAll();
    final hasWork = remaining.any(
      (e) =>
          e.status == SubmissionStatus.queued ||
          e.status == SubmissionStatus.uploading,
    );
    if (!hasWork) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> _attemptUpload(PendingEntry entry) async {
    final uploading = entry.copyWith(status: SubmissionStatus.uploading);
    await _pendingQueue.upsert(uploading);

    try {
      await _apiClient.submitEntry(
        challengeId: entry.challengeId,
        value: entry.value,
        unit: entry.unit,
        proofPath: entry.proofPath,
      );
      await _pendingQueue.upsert(
        uploading.copyWith(
          status: SubmissionStatus.verified,
          clearNextAttemptAt: true,
          lastAttemptAt: DateTime.now().toUtc(),
        ),
      );
    } on OfflineException {
      // Offline does not consume an attempt.
      await _pendingQueue.upsert(
        uploading.copyWith(
          status: SubmissionStatus.queued,
          clearNextAttemptAt: true,
          lastAttemptAt: DateTime.now().toUtc(),
        ),
      );
    } on ApiFailureException {
      final nextCount = entry.attemptCount + 1;
      if (nextCount >= AppDurations.maxAutomaticRetries) {
        await _pendingQueue.upsert(
          uploading.copyWith(
            status: SubmissionStatus.failed,
            attemptCount: nextCount,
            lastAttemptAt: DateTime.now().toUtc(),
            clearNextAttemptAt: true,
          ),
        );
      } else {
        final backoff = AppDurations.backoffForAttempt(nextCount);
        await _pendingQueue.upsert(
          uploading.copyWith(
            status: SubmissionStatus.queued,
            attemptCount: nextCount,
            lastAttemptAt: DateTime.now().toUtc(),
            nextAttemptAt: DateTime.now().toUtc().add(backoff),
          ),
        );
      }
    }
  }

  void _ensurePolling() {
    _pollTimer ??= Timer.periodic(AppDurations.queuePollInterval, (_) {
      if (_apiClient.isOffline) {
        _wasOffline = true;
        return;
      }
      if (_wasOffline) {
        _wasOffline = false;
      }
      unawaited(processQueue());
    });
  }

  Future<void> dispose() async {
    _pollTimer?.cancel();
  }
}
