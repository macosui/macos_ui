/// Returns the number of days in the given [month] of [year].
int getDaysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Whether [a] and [b] fall on the same day, ignoring the time.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Returns the number of empty cells before day 1 in the grid for the given
/// [month] of [year].
///
/// The [firstDayOfWeekIndex] is the weekday in the first column, from `0` for
/// Sunday through `6` for Saturday.
int firstDayOffset(int year, int month, int firstDayOfWeekIndex) =>
    (DateTime(year, month).weekday - firstDayOfWeekIndex) % 7;
