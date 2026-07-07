extension DurationMsExtension on int {
  int get minutesToMs => this * 60 * 1000;
  int get secondsToMs => this * 1000;
}

extension NullableStringExtension on String? {
  String orDefault(String defaultValue) {
    final value = this?.trim();
    if (value == null || value.isEmpty) {
      return defaultValue;
    }
    return value;
  }
}
