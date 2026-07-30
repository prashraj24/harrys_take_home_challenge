import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../constants/app_durations.dart';
import '../errors/app_exception.dart';
import 'api_client.dart';

class FakeApiClient implements ApiClient {
  FakeApiClient({
    bool isOffline = false,
    double failureRate = 0,
    Random? random,
    this.assetPath = 'lib/source_data/challenge_feed.json',
    this.latency = AppDurations.apiLatency,
  }) : _isOffline = isOffline,
       _failureRate = failureRate,
       _random = random ?? Random();

  final String assetPath;
  final Duration latency;
  final Random _random;

  bool _isOffline;
  double _failureRate;
  Map<String, dynamic>? _cachedFeed;

  @override
  bool get isOffline => _isOffline;

  @override
  set isOffline(bool value) => _isOffline = value;

  @override
  double get failureRate => _failureRate;

  @override
  set failureRate(double value) {
    if (value < 0 || value > 1) {
      throw ArgumentError.value(
        value,
        'failureRate',
        'Must be between 0 and 1',
      );
    }
    _failureRate = value;
  }

  @override
  Future<Map<String, dynamic>> fetchFeed() async {
    await Future<void>.delayed(latency);
    // Local fixture always loads — "offline" only blocks submitEntry so the
    // leaderboard stays usable while demos queue uploads.
    try {
      _cachedFeed ??=
          jsonDecode(await rootBundle.loadString(assetPath))
              as Map<String, dynamic>;
      return Map<String, dynamic>.from(_cachedFeed!);
    } catch (error) {
      throw FeedLoadException('Failed to load challenge feed: $error');
    }
  }

  @override
  Future<void> submitEntry({
    required String challengeId,
    required double value,
    required String unit,
    required String proofPath,
  }) async {
    await Future<void>.delayed(latency);
    if (_isOffline) {
      throw const OfflineException();
    }
    if (_random.nextDouble() < _failureRate) {
      throw const ApiFailureException();
    }
  }
}
