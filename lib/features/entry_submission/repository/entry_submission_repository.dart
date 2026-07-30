import 'dart:async';
import 'dart:developer' as developer;

import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/constants/app_durations.dart';
import '../../../core/demo/demo_settings_store.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/queue/pending_entry.dart';
import '../../../core/queue/pending_entry_queue.dart';
import '../../../core/queue/submission_status.dart';
import '../models/submission_draft.dart';

class EntrySubmissionRepository {
  EntrySubmissionRepository({
    required ApiClient apiClient,
    required PendingEntryQueue pendingQueue,
    DemoSettingsStore? demoSettings,
    Uuid? uuid,
  }) : _apiClient = apiClient,
       _pendingQueue = pendingQueue,
       _demoSettings = demoSettings ?? MemoryDemoSettingsStore(),
       _uuid = uuid ?? const Uuid();

  final ApiClient _apiClient;
  final PendingEntryQueue _pendingQueue;
  final DemoSettingsStore _demoSettings;
  final Uuid _uuid;

  Timer? _pollTimer;
  Future<void>? _inFlight;
  bool _wasOffline = false;

  /// Challenge-scoped form drafts (value + proof path), app lifetime only.
  final Map<String, SubmissionDraft> _drafts = {};

  Stream<List<PendingEntry>> watchQueue() => _pendingQueue.watch();

  Future<List<PendingEntry>> readQueue() => _pendingQueue.readAll();

  SubmissionDraft? draftFor(String challengeId) => _drafts[challengeId];

  void saveDraft({
    required String challengeId,
    required String valueText,
    String? proofPath,
  }) {
    _drafts[challengeId] = SubmissionDraft(
      valueText: valueText,
      proofPath: proofPath,
    );
  }

  void clearDraft(String challengeId) {
    _drafts.remove(challengeId);
  }

  bool get isOffline => _apiClient.isOffline;

  set isOffline(bool value) {
    final wasOffline = _apiClient.isOffline;
    _apiClient.isOffline = value;
    unawaited(_demoSettings.setOffline(value));
    if (value) {
      _wasOffline = true;
    } else if (wasOffline) {
      _wasOffline = false;
      unawaited(processQueue());
    }
  }

  double get failureRate => _apiClient.failureRate;

  set failureRate(double value) {
    _apiClient.failureRate = value;
    unawaited(_demoSettings.setFailureRate(value));
  }

  /// Rehydrate and start draining. Call once at app start after Hive is open.
  /// Does not process the queue while demo offline is persisted on.
  Future<void> start() async {
    await _pendingQueue.readAll();
    _wasOffline = _apiClient.isOffline;
    _ensurePolling();
    if (!_apiClient.isOffline) {
      await processQueue();
    }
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
    // Await the first drain so the UI can tell verified vs still-queued.
    await processQueue();
    return await _pendingQueue.getById(entry.id) ?? entry;
  }

  Future<void> retryManually(String entryId) async {
    final existing = await _pendingQueue.getById(entryId);
    if (existing == null || !existing.canManualRetry) return;

    developer.log(
      'Manual retry requested for entry $entryId '
      '(previous attempts: ${existing.attemptCount})',
      name: 'EntrySubmission',
    );

    final reset = existing.copyWith(status: SubmissionStatus.queued, attemptCount: 0, clearNextAttemptAt: true);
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
      if (entry.status == SubmissionStatus.verified || entry.status == SubmissionStatus.failed) {
        continue;
      }
      if (entry.nextAttemptAt != null && entry.nextAttemptAt!.isAfter(now)) {
        continue;
      }
      await _attemptUpload(entry);
    }

    final remaining = await _pendingQueue.readAll();
    final hasWork = remaining.any((e) => e.status == SubmissionStatus.queued || e.status == SubmissionStatus.uploading);
    if (!hasWork) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  Future<void> _attemptUpload(PendingEntry entry) async {
    final attemptNumber = entry.attemptCount + 1;
    if (entry.attemptCount > 0) {
      developer.log(
        'Retrying submission for entry ${entry.id} — '
        'attempt $attemptNumber of ${AppDurations.maxAutomaticRetries}',
        name: 'EntrySubmission',
      );
    } else {
      developer.log('Submitting entry ${entry.id} — attempt $attemptNumber', name: 'EntrySubmission');
    }

    final uploading = entry.copyWith(status: SubmissionStatus.uploading);
    await _pendingQueue.upsert(uploading);

    try {
      await _apiClient.submitEntry(
        challengeId: entry.challengeId,
        value: entry.value,
        unit: entry.unit,
        proofPath: entry.proofPath,
      );
      developer.log('Submission verified for entry ${entry.id} on attempt $attemptNumber', name: 'EntrySubmission');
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
        developer.log(
          'Submission failed for entry ${entry.id} after attempt $nextCount '
          '(max ${AppDurations.maxAutomaticRetries} reached)',
          name: 'EntrySubmission',
        );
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
        developer.log(
          'Submission attempt $nextCount failed for entry ${entry.id}; '
          'retrying in ${backoff.inSeconds}s',
          name: 'EntrySubmission',
        );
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
