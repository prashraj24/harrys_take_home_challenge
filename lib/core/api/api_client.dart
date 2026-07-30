abstract class ApiClient {
  Future<Map<String, dynamic>> fetchFeed();

  Future<void> submitEntry({
    required String challengeId,
    required double value,
    required String unit,
    required String proofPath,
  });

  bool get isOffline;
  set isOffline(bool value);

  double get failureRate;
  set failureRate(double value);
}
