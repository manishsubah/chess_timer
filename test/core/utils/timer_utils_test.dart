import 'package:chess_timer/core/utils/timer_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatDurationMs', () {
    test('formats minutes and seconds', () {
      expect(formatDurationMs(125000), '2:05');
    });

    test('formats hours when needed', () {
      expect(formatDurationMs(3661000), '1:01:01');
    });

    test('clamps negative values to zero', () {
      expect(formatDurationMs(-1000), '0:00');
    });
  });

  group('calculateProgress', () {
    test('returns ratio of remaining to initial', () {
      expect(calculateProgress(30000, 60000), 0.5);
    });

    test('clamps below zero', () {
      expect(calculateProgress(-1, 60000), 0);
    });
  });
}
