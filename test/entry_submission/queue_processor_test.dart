import 'package:flutter_test/flutter_test.dart';
import 'package:harrys_take_home_challenge/core/api/fake_api_client.dart';
import 'package:harrys_take_home_challenge/core/constants/app_durations.dart';
import 'package:harrys_take_home_challenge/core/queue/pending_entry.dart';
import 'package:harrys_take_home_challenge/core/queue/pending_entry_queue.dart';
import 'package:harrys_take_home_challenge/core/queue/submission_status.dart';
import 'package:harrys_take_home_challenge/features/entry_submission/repository/entry_submission_repository.dart';
import 'package:uuid/uuid.dart';

class InMemoryPendingEntryQueue implements PendingEntryQueue {
  final Map<String, PendingEntry> _entries = {};

  @override
  Future<PendingEntry?> getById(String id) async => _entries[id];

  @override
  Future<List<PendingEntry>> readAll() async =>
      _entries.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Future<void> upsert(PendingEntry entry) async {
    _entries[entry.id] = entry;
  }

  @override
  Future<void> upsertAll(List<PendingEntry> entries) async {
    for (final entry in entries) {
      _entries[entry.id] = entry;
    }
  }

  @override
  Stream<List<PendingEntry>> watch() async* {
    yield await readAll();
  }
}

FakeApiClient testApi({bool isOffline = false, double failureRate = 0}) {
  return FakeApiClient(isOffline: isOffline, failureRate: failureRate, latency: Duration.zero);
}

void main() {
  test('persists queued entry before upload and marks verified on success', () async {
    final api = testApi();
    final queue = InMemoryPendingEntryQueue();
    final repo = EntrySubmissionRepository(apiClient: api, pendingQueue: queue, uuid: const Uuid());

    final entry = await repo.enqueue(
      challengeId: 'chal_clock_the_3',
      value: 640,
      unit: 'seconds',
      proofPath: '/tmp/proof.jpg',
    );

    expect(entry.status, SubmissionStatus.queued);
    expect(await queue.getById(entry.id), isNotNull);

    await repo.processQueue();

    final updated = await queue.getById(entry.id);
    expect(updated?.status, SubmissionStatus.verified);
  });

  test('offline does not consume attempt count', () async {
    final api = testApi(isOffline: true);
    final queue = InMemoryPendingEntryQueue();
    final repo = EntrySubmissionRepository(apiClient: api, pendingQueue: queue);

    final entry = await repo.enqueue(
      challengeId: 'chal_clock_the_3',
      value: 640,
      unit: 'seconds',
      proofPath: '/tmp/proof.jpg',
    );
    await repo.processQueue();

    final updated = await queue.getById(entry.id);
    expect(updated?.status, SubmissionStatus.queued);
    expect(updated?.attemptCount, 0);
  });

  test('API failure increments attempts and fails after cap', () async {
    final api = testApi(failureRate: 1);
    final queue = InMemoryPendingEntryQueue();
    final repo = EntrySubmissionRepository(apiClient: api, pendingQueue: queue);

    final entry = await repo.enqueue(
      challengeId: 'chal_press_under_pressure',
      value: 90,
      unit: 'reps',
      proofPath: '/tmp/proof.mp4',
    );
    await repo.processQueue();

    for (var i = 0; i < AppDurations.maxAutomaticRetries; i++) {
      final current = await queue.getById(entry.id);
      if (current?.status == SubmissionStatus.failed) break;
      await queue.upsert(current!.copyWith(clearNextAttemptAt: true));
      await repo.processQueue();
    }

    final failed = await queue.getById(entry.id);
    expect(failed?.status, SubmissionStatus.failed);
    expect(failed?.attemptCount, AppDurations.maxAutomaticRetries);
  });

  test('manual retry resets failed entry', () async {
    final api = testApi();
    final queue = InMemoryPendingEntryQueue();
    final repo = EntrySubmissionRepository(apiClient: api, pendingQueue: queue);

    final entry = PendingEntry(
      id: 'manual-1',
      challengeId: 'chal_clock_the_3',
      value: 600,
      unit: 'seconds',
      proofPath: '/tmp/a.jpg',
      createdAt: DateTime.now().toUtc(),
      attemptCount: 5,
      status: SubmissionStatus.failed,
    );
    await queue.upsert(entry);

    await repo.retryManually(entry.id);
    final after = await queue.getById(entry.id);
    expect(after?.status, SubmissionStatus.verified);
    expect(after?.attemptCount, 0);
  });
}
