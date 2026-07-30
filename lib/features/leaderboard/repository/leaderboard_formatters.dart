import '../../../core/utils/formatters/value_formatters.dart';
import '../models/challenge.dart';

String formatCanonicalValue(double value, ChallengeMetric metric) {
  return switch (metric) {
    ChallengeMetric.elapsedSeconds => formatElapsedSeconds(value),
    ChallengeMetric.reps => '${value.round()} reps',
  };
}
