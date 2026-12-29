import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

const _custom = Color(0xFF123456);

void main() {
  group('MacosThemeData.lerp', () {
    final a = MacosThemeData(
      canvasColor: const Color(0xFF000000),
      primaryColor: const Color(0xFFFF0000),
      pushButtonTheme: const PushButtonThemeData(color: Color(0xFF000000)),
    );
    final b = MacosThemeData(
      brightness: Brightness.dark,
      canvasColor: const Color(0xFFFFFFFF),
      primaryColor: const Color(0xFF0000FF),
      pushButtonTheme: const PushButtonThemeData(color: Color(0xFFFFFFFF)),
    );

    test('interpolates the canvas color', () {
      expect(
        MacosThemeData.lerp(a, b, 0.5).canvasColor,
        Color.lerp(a.canvasColor, b.canvasColor, 0.5),
      );
    });

    test('interpolates the push button theme', () {
      expect(
        MacosThemeData.lerp(a, b, 0.5).pushButtonTheme,
        PushButtonThemeData.lerp(a.pushButtonTheme, b.pushButtonTheme, 0.5),
      );
      expect(MacosThemeData.lerp(a, b, 1).pushButtonTheme, b.pushButtonTheme);
    });
  });

  test('MacosThemeData.copyWith and merge use the new push button theme', () {
    const pushButtonTheme = PushButtonThemeData(color: Color(0xFFFF0000));
    final theme = MacosThemeData.light();

    final copy = theme.copyWith(pushButtonTheme: pushButtonTheme);
    expect(copy.pushButtonTheme.color, pushButtonTheme.color);
    expect(
      copy.pushButtonTheme.secondaryColor,
      theme.pushButtonTheme.secondaryColor,
    );
    expect(theme.merge(copy).pushButtonTheme.color, pushButtonTheme.color);
  });

  test('MacosTimePickerThemeData describes its own properties', () {
    final builder = DiagnosticPropertiesBuilder();
    MacosThemeData.light().timePickerTheme.debugFillProperties(builder);
    final names = builder.properties.map((property) => property.name);

    expect(names, contains('hourHandColor'));
    expect(names.where((name) => name!.startsWith('monthView')), isEmpty);
  });

  for (final brightness in Brightness.values) {
    group('A partly filled component theme in a ${brightness.name} theme', () {
      final defaults = MacosThemeData(brightness: brightness);

      test('keeps the date picker defaults', () {
        final theme = MacosThemeData(
          brightness: brightness,
          datePickerTheme: MacosDatePickerThemeData(backgroundColor: _custom),
        );
        expect(
          theme.datePickerTheme,
          defaults.datePickerTheme.copyWith(backgroundColor: _custom),
        );
      });

      test('keeps the time picker defaults', () {
        final theme = MacosThemeData(
          brightness: brightness,
          timePickerTheme: MacosTimePickerThemeData(backgroundColor: _custom),
        );
        expect(
          theme.timePickerTheme,
          defaults.timePickerTheme.copyWith(backgroundColor: _custom),
        );
      });

      test('keeps the scrollbar defaults', () {
        final theme = MacosThemeData(
          brightness: brightness,
          scrollbarTheme: const MacosScrollbarThemeData(
            thicknessWhileHovering: 12,
          ),
        );
        expect(theme.scrollbarTheme.thicknessWhileHovering, 12);
        expect(
          theme.scrollbarTheme.thickness,
          defaults.scrollbarTheme.thickness,
        );
        expect(
          theme.scrollbarTheme.thumbColor,
          defaults.scrollbarTheme.thumbColor,
        );
      });

      Future<void> expectBuilds(
        WidgetTester tester,
        MacosThemeData theme,
        Widget child,
      ) async {
        await tester.pumpWidget(
          MacosApp(
            theme: theme,
            darkTheme: theme,
            home: Center(child: child),
          ),
        );
        expect(tester.takeException(), isNull);
      }

      testWidgets('builds a date picker', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            datePickerTheme: MacosDatePickerThemeData(backgroundColor: _custom),
          ),
          MacosDatePicker(onDateChanged: (_) {}),
        );
        final backgrounds = tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(MacosDatePicker),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((box) => box.color);
        expect(backgrounds, contains(_custom));
      });

      testWidgets('builds a time picker', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            timePickerTheme: MacosTimePickerThemeData(backgroundColor: _custom),
          ),
          MacosTimePicker(
            style: TimePickerStyle.textual,
            onTimeChanged: (_) {},
          ),
        );
      });

      testWidgets('builds a help button', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            helpButtonTheme: const HelpButtonThemeData(color: _custom),
          ),
          HelpButton(onPressed: () {}),
        );
      });

      testWidgets('builds an icon button', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            macosIconButtonTheme: const MacosIconButtonThemeData(
              backgroundColor: _custom,
            ),
          ),
          MacosIconButton(
            icon: const MacosIcon(CupertinoIcons.add),
            onPressed: () {},
          ),
        );
      });

      testWidgets('builds a popup button', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            popupButtonTheme: const MacosPopupButtonThemeData(
              popupColor: _custom,
            ),
          ),
          MacosPopupButton<int>(
            value: 1,
            onChanged: (_) {},
            items: const [MacosPopupMenuItem(value: 1, child: Text('One'))],
          ),
        );
      });

      testWidgets('builds a pulldown button', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            pulldownButtonTheme: const MacosPulldownButtonThemeData(
              pulldownColor: _custom,
            ),
          ),
          MacosPulldownButton(
            title: 'Actions',
            items: [
              MacosPulldownMenuItem(title: const Text('One'), onTap: () {}),
            ],
          ),
        );
      });

      testWidgets('builds a tooltip', (tester) async {
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            tooltipTheme: const MacosTooltipThemeData(height: 40),
          ),
          const MacosTooltip(message: 'Tip', child: Text('Target')),
        );
      });

      testWidgets('builds a scrollbar', (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await expectBuilds(
          tester,
          MacosThemeData(
            brightness: brightness,
            scrollbarTheme: const MacosScrollbarThemeData(thickness: 4),
          ),
          MacosScrollbar(
            controller: controller,
            child: SingleChildScrollView(
              controller: controller,
              child: const SizedBox(height: 2000),
            ),
          ),
        );
      });
    });
  }
}
