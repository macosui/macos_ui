import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

/// The styles of [typography] by name.
Map<String, TextStyle> _styles(MacosTypography typography) => {
  'largeTitle': typography.largeTitle,
  'title1': typography.title1,
  'title2': typography.title2,
  'title3': typography.title3,
  'headline': typography.headline,
  'subheadline': typography.subheadline,
  'body': typography.body,
  'callout': typography.callout,
  'footnote': typography.footnote,
  'caption1': typography.caption1,
  'caption2': typography.caption2,
};

/// A typography whose styles all have a different font size, from [firstSize].
MacosTypography _numbered(double firstSize) {
  TextStyle style(int index) => TextStyle(fontSize: firstSize + index);
  return MacosTypography(
    color: MacosColors.black,
    largeTitle: style(0),
    title1: style(1),
    title2: style(2),
    title3: style(3),
    headline: style(4),
    subheadline: style(5),
    body: style(6),
    callout: style(7),
    footnote: style(8),
    caption1: style(9),
    caption2: style(10),
  );
}

void main() {
  const emptyStyle = TextStyle();
  const empty = MacosTypography.raw(
    largeTitle: emptyStyle,
    title1: emptyStyle,
    title2: emptyStyle,
    title3: emptyStyle,
    headline: emptyStyle,
    subheadline: emptyStyle,
    body: emptyStyle,
    callout: emptyStyle,
    footnote: emptyStyle,
    caption1: emptyStyle,
    caption2: emptyStyle,
  );

  test('merge combines each style with its counterpart', () {
    final typography = _numbered(10);
    expect(_styles(typography.merge(empty)), _styles(typography));
  });

  test('lerp interpolates each style with its counterpart', () {
    final result = MacosTypography.lerp(_numbered(10), _numbered(30), 0.5);
    expect(
      _styles(result).map((name, style) => MapEntry(name, style.fontSize)),
      _styles(_numbered(20))
          .map((name, style) => MapEntry(name, style.fontSize)),
    );
  });

  test('MacosFontWeight.lerp reaches the heaviest weights', () {
    expect(
      MacosFontWeight.lerp(MacosFontWeight.w400, MacosFontWeight.w900, 1),
      MacosFontWeight.w900,
    );
    expect(
      MacosFontWeight.lerp(MacosFontWeight.w800, MacosFontWeight.w860, 0),
      MacosFontWeight.w800,
    );
  });
}
