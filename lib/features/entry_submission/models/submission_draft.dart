import 'package:equatable/equatable.dart';

/// In-memory form draft for a challenge (app lifecycle only).
final class SubmissionDraft extends Equatable {
  const SubmissionDraft({
    required this.valueText,
    this.proofPath,
  });

  final String valueText;
  final String? proofPath;

  @override
  List<Object?> get props => [valueText, proofPath];
}
