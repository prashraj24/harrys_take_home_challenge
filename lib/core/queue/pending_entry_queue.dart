import 'pending_entry.dart';

/// Shared persistence contract for the submission queue.
abstract class PendingEntryQueue {
  Stream<List<PendingEntry>> watch();

  Future<List<PendingEntry>> readAll();

  Future<void> upsert(PendingEntry entry);

  Future<void> upsertAll(List<PendingEntry> entries);

  Future<PendingEntry?> getById(String id);
}
