import 'dart:ui';

/// Returns [color] as a plain [Color] with the same component values.
///
/// [Color.lerp] always returns a plain [Color], which is never equal to a
/// subclass such as `MacosColor`, even when the component values match. Use
/// this for theme fixtures that are compared with the result of a `lerp`.
Color plainColor(Color color) {
  return Color.from(
    alpha: color.a,
    red: color.r,
    green: color.g,
    blue: color.b,
    colorSpace: color.colorSpace,
  );
}
