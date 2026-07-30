String formatElapsedSeconds(double totalSeconds) {
  final seconds = totalSeconds.round();
  final minutes = seconds ~/ 60;
  final rem = seconds % 60;
  return '$minutes:${rem.toString().padLeft(2, '0')}';
}

double? parseTimeToSeconds(String input) {
  final parts = input.trim().split(':');
  if (parts.length != 2) return null;
  final minutes = int.tryParse(parts[0]);
  final seconds = int.tryParse(parts[1]);
  if (minutes == null || seconds == null) return null;
  if (seconds < 0 || seconds > 59 || minutes < 0) return null;
  return (minutes * 60 + seconds).toDouble();
}

double? parseReps(String input) {
  final value = int.tryParse(input.trim());
  if (value == null || value < 0) return null;
  return value.toDouble();
}
