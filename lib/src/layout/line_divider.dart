import 'package:macos_ui/src/library.dart';

/// A thin line that separates content, drawn horizontally or vertically.
class LineDivider extends StatelessWidget {
  /// Creates a [LineDivider].
  const LineDivider({
    super.key,
    this.axis = Axis.horizontal,
    required this.color,
    required this.extent,
    this.thickness = 1.0,
    this.indent = 0.0,
    this.endIndent = 0.0,
  });

  /// The direction in which the line is drawn.
  ///
  /// Defaults to [Axis.horizontal].
  final Axis axis;

  /// The color of the line.
  final Color color;

  /// The space taken across the line.
  ///
  /// This is the height of a horizontal divider, and the width of a vertical
  /// one.
  final double extent;

  /// The thickness of the line.
  ///
  /// Defaults to `1.0`.
  final double thickness;

  /// The empty space before the start of the line.
  ///
  /// Defaults to `0.0`.
  final double indent;

  /// The empty space after the end of the line.
  ///
  /// Defaults to `0.0`.
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    // The line is painted as a border so that it stays visible when [extent]
    // is 0, which the date picker relies on.
    final side = BorderSide(color: color, width: thickness);
    return switch (axis) {
      Axis.horizontal => SizedBox(
        height: extent,
        child: Center(
          child: Container(
            height: thickness,
            margin: EdgeInsetsDirectional.only(start: indent, end: endIndent),
            decoration: BoxDecoration(border: Border(bottom: side)),
          ),
        ),
      ),
      Axis.vertical => SizedBox(
        width: extent,
        child: Center(
          child: Container(
            width: thickness,
            margin: EdgeInsetsDirectional.only(top: indent, bottom: endIndent),
            decoration: BoxDecoration(border: Border(left: side)),
          ),
        ),
      ),
    };
  }
}
