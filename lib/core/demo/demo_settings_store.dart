import 'package:hive_flutter/hive_flutter.dart';

/// Persists stub/demo network controls so "Simulate offline" survives
/// force-kill and hot restart.
abstract class DemoSettingsStore {
  bool get isOffline;
  double get failureRate;

  Future<void> setOffline(bool value);
  Future<void> setFailureRate(double value);
}

class HiveDemoSettingsStore implements DemoSettingsStore {
  HiveDemoSettingsStore(this._box);

  static const String boxName = 'demo_settings';
  static const String _offlineKey = 'is_offline';
  static const String _failureRateKey = 'failure_rate';

  final Box<dynamic> _box;

  static Future<HiveDemoSettingsStore> open() async {
    final box = await Hive.openBox<dynamic>(boxName);
    return HiveDemoSettingsStore(box);
  }

  @override
  bool get isOffline => _box.get(_offlineKey, defaultValue: false) as bool;

  @override
  double get failureRate {
    final value = _box.get(_failureRateKey, defaultValue: 0.0);
    return (value as num).toDouble();
  }

  @override
  Future<void> setOffline(bool value) => _box.put(_offlineKey, value);

  @override
  Future<void> setFailureRate(double value) =>
      _box.put(_failureRateKey, value);
}

/// In-memory fallback (tests / if Hive store isn't wired).
class MemoryDemoSettingsStore implements DemoSettingsStore {
  MemoryDemoSettingsStore({
    this.isOffline = false,
    this.failureRate = 0,
  });

  @override
  bool isOffline;

  @override
  double failureRate;

  @override
  Future<void> setOffline(bool value) async {
    isOffline = value;
  }

  @override
  Future<void> setFailureRate(double value) async {
    failureRate = value;
  }
}
