import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/src/utils/date_utils.dart';

void main() {
  group('getDaysInMonth', () {
    test('returns the length of each kind of month', () {
      expect(getDaysInMonth(2023, 1), 31);
      expect(getDaysInMonth(2023, 4), 30);
      expect(getDaysInMonth(2023, 12), 31);
    });

    test('handles leap years', () {
      expect(getDaysInMonth(2023, 2), 28);
      expect(getDaysInMonth(2024, 2), 29);
      expect(getDaysInMonth(1900, 2), 28);
      expect(getDaysInMonth(2000, 2), 29);
    });
  });

  group('isSameDay', () {
    test('ignores the time', () {
      expect(
        isSameDay(DateTime(2023, 4, 5), DateTime(2023, 4, 5, 23, 59)),
        isTrue,
      );
    });

    test('is false for a different day, month, or year', () {
      final date = DateTime(2023, 4, 5);
      expect(isSameDay(date, DateTime(2023, 4, 6)), isFalse);
      expect(isSameDay(date, DateTime(2023, 5, 5)), isFalse);
      expect(isSameDay(date, DateTime(2024, 4, 5)), isFalse);
    });
  });

  group('firstDayOffset', () {
    test('for a month starting on a Sunday', () {
      expect(firstDayOffset(2023, 10, 0), 0);
      expect(firstDayOffset(2023, 10, 1), 6);
    });

    test('for a month starting on a Saturday', () {
      expect(firstDayOffset(2023, 4, 0), 6);
      expect(firstDayOffset(2023, 4, 1), 5);
    });

    test('for a month starting on a Monday', () {
      expect(firstDayOffset(2023, 5, 0), 1);
      expect(firstDayOffset(2023, 5, 1), 0);
    });
  });
}
