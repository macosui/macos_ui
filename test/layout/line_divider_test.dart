import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/src/layout/line_divider.dart';

void main() {
  const color = Color(0xFF123456);

  Future<void> pump(WidgetTester tester, LineDivider divider) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SizedBox(width: 200, height: 100, child: divider)),
      ),
    );
  }

  // Lets the divider choose its own size across the line.
  Future<void> pumpLoose(WidgetTester tester, LineDivider divider) {
    final horizontal = divider.axis == Axis.horizontal;
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: Flex(
              direction: horizontal ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [divider],
            ),
          ),
        ),
      ),
    );
  }

  final line = find.descendant(
    of: find.byType(LineDivider),
    matching: find.byType(DecoratedBox),
  );

  Border borderOf(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(line);
    return (box.decoration as BoxDecoration).border! as Border;
  }

  group('LineDivider', () {
    testWidgets('horizontal takes its extent and fills the width', (
      tester,
    ) async {
      await pumpLoose(tester, const LineDivider(color: color, extent: 8));

      expect(tester.getSize(find.byType(LineDivider)), const Size(200, 8));
      expect(tester.getSize(line), const Size(200, 1));
    });

    testWidgets('vertical takes its extent and fills the height', (
      tester,
    ) async {
      await pumpLoose(
        tester,
        const LineDivider(axis: Axis.vertical, color: color, extent: 8),
      );

      expect(tester.getSize(find.byType(LineDivider)), const Size(8, 100));
      expect(tester.getSize(line), const Size(1, 100));
    });

    testWidgets('indents shorten a horizontal line', (tester) async {
      await pump(
        tester,
        const LineDivider(color: color, extent: 8, indent: 5, endIndent: 15),
      );

      final outer = tester.getRect(find.byType(LineDivider));
      final inner = tester.getRect(line);
      expect(inner.left, outer.left + 5);
      expect(inner.right, outer.right - 15);
    });

    testWidgets('indents shorten a vertical line', (tester) async {
      await pump(
        tester,
        const LineDivider(
          axis: Axis.vertical,
          color: color,
          extent: 8,
          indent: 5,
          endIndent: 15,
        ),
      );

      final outer = tester.getRect(find.byType(LineDivider));
      final inner = tester.getRect(line);
      expect(inner.top, outer.top + 5);
      expect(inner.bottom, outer.bottom - 15);
    });

    testWidgets('with an extent of 0 takes no space but still paints', (
      tester,
    ) async {
      await pumpLoose(tester, const LineDivider(color: color, extent: 0));

      expect(tester.getSize(find.byType(LineDivider)), const Size(200, 0));
      expect(find.byType(LineDivider), paints..path(color: color));
    });

    testWidgets('passes color and thickness to the bottom border', (
      tester,
    ) async {
      await pump(
        tester,
        const LineDivider(color: color, extent: 8, thickness: 3),
      );

      expect(borderOf(tester).bottom, const BorderSide(color: color, width: 3));
      expect(borderOf(tester).left, BorderSide.none);
      expect(tester.getSize(line).height, 3);
    });

    testWidgets('passes color and thickness to the left border', (
      tester,
    ) async {
      await pump(
        tester,
        const LineDivider(
          axis: Axis.vertical,
          color: color,
          extent: 8,
          thickness: 3,
        ),
      );

      expect(borderOf(tester).left, const BorderSide(color: color, width: 3));
      expect(borderOf(tester).bottom, BorderSide.none);
      expect(tester.getSize(line).width, 3);
    });
  });
}
