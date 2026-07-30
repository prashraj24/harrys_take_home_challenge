sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class OfflineException extends AppException {
  const OfflineException([
    super.message = 'Device is offline. Will retry when connectivity returns.',
  ]);
}

final class ApiFailureException extends AppException {
  const ApiFailureException([super.message = 'Upload failed against the API.']);
}

final class FeedLoadException extends AppException {
  const FeedLoadException([super.message = 'Failed to load challenge feed.']);
}
