import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import 'pending_entry.dart';
import 'pending_entry_queue.dart';

class HivePendingEntryQueue implements PendingEntryQueue {
  HivePendingEntryQueue(this._box);

  static const String boxName = 'pending_entries';

  final Box<String> _box;
  final _controller = StreamController<List<PendingEntry>>.broadcast();

  static Future<HivePendingEntryQueue> open() async {
    final box = await Hive.openBox<String>(boxName);
    final queue = HivePendingEntryQueue(box);
    queue._emit();
    return queue;
  }

  @override
  Stream<List<PendingEntry>> watch() async* {
    yield await readAll();
    yield* _controller.stream;
  }

  @override
  Future<List<PendingEntry>> readAll() async {
    final entries =
        _box.values
            .map(
              (raw) => PendingEntry.fromJson(
                jsonDecode(raw) as Map<String, dynamic>,
              ),
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return entries;
  }

  @override
  Future<void> upsert(PendingEntry entry) async {
    await _box.put(entry.id, jsonEncode(entry.toJson()));
    _emit();
  }

  @override
  Future<void> upsertAll(List<PendingEntry> entries) async {
    final map = <String, String>{
      for (final entry in entries) entry.id: jsonEncode(entry.toJson()),
    };
    await _box.putAll(map);
    _emit();
  }

  @override
  Future<PendingEntry?> getById(String id) async {
    final raw = _box.get(id);
    if (raw == null) return null;
    return PendingEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  void _emit() {
    final entries =
        _box.values
            .map(
              (raw) => PendingEntry.fromJson(
                jsonDecode(raw) as Map<String, dynamic>,
              ),
            )
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (!_controller.isClosed) {
      _controller.add(entries);
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
