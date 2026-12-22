import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

/// The box which draws the dialog's borders.
final _dialogBox = find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.foregroundDecoration != null &&
      widget.padding == const EdgeInsets.symmetric(horizontal: 16.0),
);

MacosAlertDialog _dialog({
  VoidCallback? onPrimary,
  bool secondary = false,
  Widget? suppress,
}) {
  return MacosAlertDialog(
    appIcon: const SizedBox(width: 56, height: 56),
    title: const Text('Title'),
    message: const Text('Message'),
    primaryButton: PushButton(
      controlSize: ControlSize.large,
      onPressed: onPrimary ?? () {},
      child: const Text('Primary'),
    ),
    secondaryButton: secondary
        ? PushButton(
            controlSize: ControlSize.large,
            onPressed: () {},
            child: const Text('Secondary'),
          )
        : null,
    suppress: suppress,
  );
}

void _setWindowSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

Future<Color> _colorAt(WidgetTester tester, Offset position) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final color = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final offset =
        (position.dy.toInt() * image.width + position.dx.toInt()) * 4;
    final color = Color.fromARGB(
      bytes!.getUint8(offset + 3),
      bytes.getUint8(offset),
      bytes.getUint8(offset + 1),
      bytes.getUint8(offset + 2),
    );
    image.dispose();
    return color;
  });
  return color!;
}

void main() {
  group('MacosAlertDialog', () {
    testWidgets('is centered and keeps its size', (tester) async {
      _setWindowSize(tester, const Size(800, 600));
      await tester.pumpWidget(MacosApp(home: _dialog()));

      expect(tester.getCenter(_dialogBox), const Offset(400, 300));
      expect(tester.getSize(_dialogBox), const Size(296, 190));
    });

    testWidgets('keeps its insets in a small window', (tester) async {
      _setWindowSize(tester, const Size(300, 400));
      await tester.pumpWidget(MacosApp(home: _dialog()));

      final constraints = tester
          .renderObject<RenderBox>(_dialogBox)
          .constraints;
      expect(constraints.maxWidth, 220);
      expect(constraints.maxHeight, 352);
      expect(tester.getRect(_dialogBox).left, 40);
      expect(tester.getRect(_dialogBox).right, 260);
    });

    testWidgets('moves out of the way of view insets', (tester) async {
      _setWindowSize(tester, const Size(800, 600));
      await tester.pumpWidget(MacosApp(home: _dialog()));

      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await tester.pump();
      expect(tester.getCenter(_dialogBox).dy, 300);

      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(_dialogBox).dy, lessThan(300));
      expect(tester.getCenter(_dialogBox).dy, greaterThan(200));

      await tester.pumpAndSettle();
      expect(tester.getCenter(_dialogBox), const Offset(400, 200));
    });

    testWidgets('has the dialog semantics role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(MacosApp(home: _dialog()));

      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().role == ui.SemanticsRole.dialog,
        ),
        findsOne,
      );
      handle.dispose();
    });

    for (final (name, theme, color) in [
      ('light', MacosThemeData.light(), const Color(0xFFF2F2F7)),
      (
        'dark',
        MacosThemeData.dark(),
        MacosColors.controlBackgroundColor.darkColor,
      ),
    ]) {
      testWidgets('has the $name background color', (tester) async {
        _setWindowSize(tester, const Size(800, 600));
        await tester.pumpWidget(
          RepaintBoundary(
            child: MacosApp(theme: theme, darkTheme: theme, home: _dialog()),
          ),
        );

        final position = tester.getTopLeft(_dialogBox) + const Offset(8, 20);
        expect(await _colorAt(tester, position), isSameColorAs(color));
      });
    }

    testWidgets('builds with one button', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        MacosApp(home: _dialog(onPrimary: () => presses++)),
      );

      await tester.tap(find.text('Primary'));
      expect(presses, 1);
      expect(find.byType(PushButton), findsOne);
    });

    testWidgets('builds with two buttons', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        MacosApp(home: _dialog(onPrimary: () => presses++, secondary: true)),
      );

      await tester.tap(find.text('Primary'));
      expect(presses, 1);
      expect(find.byType(PushButton), findsNWidgets(2));
    });

    testWidgets('builds with a suppress widget', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        MacosApp(
          home: _dialog(
            onPrimary: () => presses++,
            suppress: const Text('Suppress'),
          ),
        ),
      );

      await tester.tap(find.text('Primary'));
      expect(presses, 1);
      expect(find.text('Suppress'), findsOne);
    });
  });

  group('showMacosAlertDialog', () {
    for (final dismissible in [true, false]) {
      testWidgets('barrierDismissible: $dismissible', (tester) async {
        await tester.pumpWidget(
          MacosApp(
            home: Builder(
              builder: (context) => Center(
                child: PushButton(
                  controlSize: ControlSize.large,
                  onPressed: () => showMacosAlertDialog(
                    context: context,
                    barrierDismissible: dismissible,
                    builder: (_) => _dialog(),
                  ),
                  child: const Text('Show'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();

        // A tap on an empty part of the dialog does not reach the barrier.
        await tester.tapAt(tester.getTopLeft(_dialogBox) + const Offset(8, 20));
        await tester.pumpAndSettle();
        expect(find.byType(MacosAlertDialog), findsOne);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(
          find.byType(MacosAlertDialog),
          dismissible ? findsNothing : findsOne,
        );
      });
    }
  });
}
