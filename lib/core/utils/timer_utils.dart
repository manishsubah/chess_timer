import 'package:chess_timer/core/utils/extensions.dart';

String formatDurationMs(int milliseconds) {
  final clamped = clampRemainingMs(milliseconds);
  final totalSeconds = (clamped / 1000).floor();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

int clampRemainingMs(int milliseconds) {
  return milliseconds < 0 ? 0 : milliseconds;
}

double calculateProgress(int remainingMs, int initialMs) {
  if (initialMs <= 0) {
    return 0;
  }
  final progress = remainingMs / initialMs;
  if (progress < 0) {
    return 0;
  }
  if (progress > 1) {
    return 1;
  }
  return progress;
}

int minutesToMilliseconds(int minutes) => minutes.minutesToMs;

int secondsToMilliseconds(int seconds) => seconds.secondsToMs;
