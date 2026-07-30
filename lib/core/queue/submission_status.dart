enum SubmissionStatus {
  queued,
  uploading,
  failed,
  verified;

  static SubmissionStatus fromWire(String value) {
    return SubmissionStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => throw FormatException('Unknown submission status: $value'),
    );
  }
}
