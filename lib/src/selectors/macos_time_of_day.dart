import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/library.dart';

/// A time of day, without a date or time zone.
///
/// The time is on a 24-hour clock.
///
/// See also:
///
/// * [MacosTimePicker], which lets the user choose a time.
@immutable
class MacosTimeOfDay {
  /// Creates a [MacosTimeOfDay].
  ///
  /// The [hour] must be between 0 and 23, and the [minute] must be between 0
  /// and 59.
  const MacosTimeOfDay({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// Creates a [MacosTimeOfDay] from the hour and minute of [time].
  MacosTimeOfDay.fromDateTime(DateTime time)
    : hour = time.hour,
      minute = time.minute;

  /// Creates a [MacosTimeOfDay] for the current time.
  factory MacosTimeOfDay.now() => MacosTimeOfDay.fromDateTime(DateTime.now());

  /// The hour of the day, from 0 to 23.
  final int hour;

  /// The minute of the hour, from 0 to 59.
  final int minute;

  /// Copies this [MacosTimeOfDay] into another.
  MacosTimeOfDay copyWith({int? hour, int? minute}) {
    return MacosTimeOfDay(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MacosTimeOfDay &&
        other.hour == hour &&
        other.minute == minute;
  }

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() {
    final paddedHour = hour.toString().padLeft(2, '0');
    final paddedMinute = minute.toString().padLeft(2, '0');
    return 'MacosTimeOfDay($paddedHour:$paddedMinute)';
  }
}
