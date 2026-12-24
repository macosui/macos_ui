import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

void main() {
  group('MacosTimeOfDay', () {
    test('is equal to a time with the same hour and minute', () {
      const time = MacosTimeOfDay(hour: 9, minute: 30);
      // Not const, so that the two are not the same instance.
      final other = MacosTimeOfDay.fromDateTime(DateTime(2026, 1, 1, 9, 30));
      expect(other, time);
      expect(other.hashCode, time.hashCode);
    });

    test('is not equal to a time with a different hour', () {
      expect(
        const MacosTimeOfDay(hour: 9, minute: 30),
        isNot(const MacosTimeOfDay(hour: 10, minute: 30)),
      );
    });

    test('is not equal to a time with a different minute', () {
      expect(
        const MacosTimeOfDay(hour: 9, minute: 30),
        isNot(const MacosTimeOfDay(hour: 9, minute: 31)),
      );
    });

    test('fromDateTime takes the hour and minute', () {
      expect(
        MacosTimeOfDay.fromDateTime(DateTime(2026, 1, 2, 23, 59, 58)),
        const MacosTimeOfDay(hour: 23, minute: 59),
      );
    });

    test('now is the current time', () {
      final before = DateTime.now();
      final now = MacosTimeOfDay.now();
      final after = DateTime.now();
      // Either reading may fall on the other side of a minute boundary.
      expect(
        now,
        anyOf(
          MacosTimeOfDay.fromDateTime(before),
          MacosTimeOfDay.fromDateTime(after),
        ),
      );
    });

    test('copyWith replaces only the given fields', () {
      const time = MacosTimeOfDay(hour: 9, minute: 30);
      expect(time.copyWith(), time);
      expect(
        time.copyWith(hour: 21),
        const MacosTimeOfDay(hour: 21, minute: 30),
      );
      expect(
        time.copyWith(minute: 45),
        const MacosTimeOfDay(hour: 9, minute: 45),
      );
    });

    test('toString pads the hour and minute', () {
      expect(
        const MacosTimeOfDay(hour: 9, minute: 5).toString(),
        'MacosTimeOfDay(09:05)',
      );
    });

    test('asserts that the hour and minute are in range', () {
      for (final hour in [-1, 24]) {
        expect(
          () => MacosTimeOfDay(hour: hour, minute: 0),
          throwsAssertionError,
        );
      }
      for (final minute in [-1, 60]) {
        expect(
          () => MacosTimeOfDay(hour: 0, minute: minute),
          throwsAssertionError,
        );
      }
    });
  });
}
