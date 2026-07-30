abstract final class AppDurations {
  static const Duration apiLatency = Duration(milliseconds: 600);
  static const Duration queuePollInterval = Duration(seconds: 2);
  static const Duration snackBar = Duration(seconds: 3);

  static const List<Duration> retryBackoffSteps = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 16),
    Duration(seconds: 32),
  ];

  static const Duration retryBackoffCap = Duration(seconds: 60);
  static const int maxAutomaticRetries = 5; //? Change here for retry count

  static Duration backoffForAttempt(int attemptCount) {
    if (attemptCount <= 0) {
      return Duration.zero;
    }
    final index = attemptCount - 1;
    if (index >= retryBackoffSteps.length) {
      return retryBackoffCap;
    }
    return retryBackoffSteps[index];
  }
}
