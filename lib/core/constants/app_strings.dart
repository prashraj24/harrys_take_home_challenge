abstract final class AppStrings {
  static const String appTitle = "Harry's Challenges";
  static const String leaderboardTitle = 'Leaderboard';
  static const String submitTitle = 'Submit Entry';
  static const String enterChallenge = 'Enter Challenge';
  static const String submit = 'Submit';
  static const String submitting = 'Submitting…';
  static const String retry = 'Retry';
  static const String next = 'Next';
  static const String back = 'Back';
  static const String loading = 'Loading…';
  static const String emptyLeaderboard = 'No eligible entries yet.';
  static const String errorGeneric = 'Something went wrong.';
  static const String errorLoadFeed = 'Could not load the challenge feed.';
  static const String disclaimer =
      'Entries are ranked from verified results only. Pending uploads appear '
      'separately until they succeed.';

  static const String categoryAll = 'All';
  static const String categoryOpenMale = 'Open Male';
  static const String categoryOpenFemale = 'Open Female';
  static const String categoryMasters = 'Masters 40+';

  static const String localAthleteName = 'You';
  static const String localAthleteId = 'ath_local';

  static const String valueLabelTime = 'Elapsed time (mm:ss)';
  static const String valueLabelReps = 'Reps';
  static const String valueHintTime = '10:42';
  static const String valueHintReps = '84';
  static const String valueRequired = 'Enter a result to submit.';
  static const String valueInvalidTime = 'Use mm:ss (e.g. 10:42).';
  static const String valueInvalidReps = 'Enter a whole number of reps.';
  static const String proofRequired = 'Attach a proof file.';
  static const String pickProof = 'Choose proof file';
  static const String changeProof = 'Change proof file';
  static const String noProofSelected = 'No file selected';

  static const String statusQueued = 'Queued';
  static const String statusUploading = 'Uploading';
  static const String statusFailed = 'Failed';
  static const String statusVerified = 'Verified';
  static const String statusPending = 'Pending';
  static const String statusOfflineWaiting = 'Waiting for connection';

  static const String debugPanelTitle = 'Debug / demo';
  static const String simulateOffline = 'Simulate offline';
  static const String simulateFailure = 'Simulate 50% failure rate';
  static const String debugOfflineShort = 'Offline';
  static const String debugFlakyShort = '50% fail';

  static const String integrityTitle = 'Data integrity';
  static const String integrityDuplicateActivity =
      'Duplicate source activity across athletes';
  static const String integrityMembership =
      'Verified entry from non-member on membership-required challenge';

  static const String submissionQueuedFeedback =
      'Entry saved and queued for upload.';
  static const String submissionSuccessFeedback =
      'Entry submitted successfully';
  static const String submissionVerifiedFeedback = 'Entry verified.';
  static const String submissionFailedFeedback =
      'Upload failed. Tap Retry to try again.';

  static const String yourPendingResult = 'Your pending result';
  static const String yourFailedResult = 'Upload failed';
  static const String yourLocalVerified = 'Your verified result (local)';
}
