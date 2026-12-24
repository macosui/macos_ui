import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

const _color = Color(0xFF000000);
const _style = TextStyle(fontSize: 42);

void main() {
  test('equal typographies have the same hashCode', () {
    final typography1 = MacosTypography(color: _color);
    final typography2 = MacosTypography(color: _color);

    expect(typography1, equals(typography2));
    expect(typography1.hashCode, typography2.hashCode);
  });

  test('typographies with different body styles are unequal', () {
    expect(
      MacosTypography(color: _color, body: _style),
      isNot(equals(MacosTypography(color: _color))),
    );
  });

  test('typographies with different headline styles are unequal', () {
    expect(
      MacosTypography(color: _color, headline: _style),
      isNot(equals(MacosTypography(color: _color))),
    );
  });

  test('darkOpaque differs from lightOpaque', () {
    expect(
      MacosTypography.darkOpaque(),
      isNot(equals(MacosTypography.lightOpaque())),
    );
  });

  test('merge with null returns an equal typography', () {
    final typography = MacosTypography(color: _color);

    expect(typography.merge(null), equals(typography));
  });

  test("merge takes the other typography's styles", () {
    final other = MacosTypography(
      color: _color,
      body: _style,
      headline: _style,
    );

    final merged = MacosTypography(color: _color).merge(other);

    expect(merged.body.fontSize, 42);
    expect(merged.headline.fontSize, 42);
  });
}
