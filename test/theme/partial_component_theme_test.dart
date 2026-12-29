import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

const _color = Color(0xFFFF0000);

void main() {
  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(MacosApp(home: Center(child: child)));
  }

  group('A component theme widget that sets only some values', () {
    testWidgets('fills the rest of MacosDatePickerTheme', (tester) async {
      await pump(
        tester,
        MacosDatePickerTheme(
          data: MacosDatePickerThemeData(backgroundColor: _color),
          child: MacosDatePicker(onDateChanged: (_) {}),
        ),
      );

      final context = tester.element(find.byType(MacosDatePicker));
      expect(
        MacosDatePickerTheme.of(context),
        MacosTheme.of(context).datePickerTheme
            .copyWith(backgroundColor: _color),
      );
    });

    testWidgets('fills the rest of MacosTimePickerTheme', (tester) async {
      await pump(
        tester,
        MacosTimePickerTheme(
          data: MacosTimePickerThemeData(backgroundColor: _color),
          child: MacosTimePicker(onTimeChanged: (_) {}),
        ),
      );

      final context = tester.element(find.byType(MacosTimePicker));
      expect(
        MacosTimePickerTheme.of(context),
        MacosTheme.of(context).timePickerTheme
            .copyWith(backgroundColor: _color),
      );
    });

    testWidgets('fills the rest of HelpButtonTheme', (tester) async {
      await pump(
        tester,
        const HelpButtonTheme(
          data: HelpButtonThemeData(color: _color),
          child: HelpButton(),
        ),
      );

      final context = tester.element(find.byType(HelpButton));
      final theme = HelpButtonTheme.of(context);
      expect(theme.color, _color);
      expect(
        theme.disabledColor,
        MacosTheme.of(context).helpButtonTheme.disabledColor,
      );
    });

    testWidgets('fills the rest of MacosIconButtonTheme', (tester) async {
      await pump(
        tester,
        const MacosIconButtonTheme(
          data: MacosIconButtonThemeData(backgroundColor: _color),
          child: MacosIconButton(icon: SizedBox()),
        ),
      );

      final context = tester.element(find.byType(MacosIconButton));
      expect(
        MacosIconButtonTheme.of(context),
        MacosTheme.of(context).iconButtonTheme
            .copyWith(backgroundColor: _color),
      );
    });

    testWidgets('fills the rest of MacosPopupButtonTheme', (tester) async {
      await pump(
        tester,
        MacosPopupButtonTheme(
          data: const MacosPopupButtonThemeData(highlightColor: _color),
          child: MacosPopupButton<int>(
            value: 1,
            onChanged: (_) {},
            items: const [MacosPopupMenuItem(value: 1, child: Text('One'))],
          ),
        ),
      );

      final context = tester.element(find.byType(MacosPopupButton<int>));
      final theme = MacosPopupButtonTheme.of(context);
      final defaults = MacosTheme.of(context).popupButtonTheme;
      expect(theme.highlightColor, _color);
      expect(theme.backgroundColor, defaults.backgroundColor);
      expect(theme.popupColor, defaults.popupColor);
    });

    testWidgets('fills the rest of MacosPulldownButtonTheme', (tester) async {
      await pump(
        tester,
        MacosPulldownButtonTheme(
          data: const MacosPulldownButtonThemeData(highlightColor: _color),
          child: MacosPulldownButton(
            title: 'Menu',
            items: [
              MacosPulldownMenuItem(title: const Text('One'), onTap: () {}),
            ],
          ),
        ),
      );

      final context = tester.element(find.byType(MacosPulldownButton));
      final theme = MacosPulldownButtonTheme.of(context);
      final defaults = MacosTheme.of(context).pulldownButtonTheme;
      expect(theme.highlightColor, _color);
      expect(theme.backgroundColor, defaults.backgroundColor);
      expect(theme.pulldownColor, defaults.pulldownColor);
      expect(theme.iconColor, defaults.iconColor);
    });

    testWidgets('fills the rest of MacosScrollbarTheme', (tester) async {
      await pump(
        tester,
        const MacosScrollbarTheme(
          data: MacosScrollbarThemeData(thumbColor: _color),
          child: MacosScrollbar(child: SizedBox()),
        ),
      );

      final context = tester.element(find.byType(MacosScrollbar));
      expect(
        MacosScrollbarTheme.of(context),
        MacosTheme.of(context).scrollbarTheme.copyWith(thumbColor: _color),
      );
    });

    testWidgets('fills the rest of MacosSearchFieldTheme', (tester) async {
      await pump(
        tester,
        const MacosSearchFieldTheme(
          data: MacosSearchFieldThemeData(highlightColor: _color),
          child: SizedBox(),
        ),
      );

      final context = tester.element(
        find.descendant(
          of: find.byType(MacosSearchFieldTheme),
          matching: find.byType(SizedBox),
        ),
      );
      final theme = MacosSearchFieldTheme.of(context);
      expect(theme.highlightColor, _color);
      expect(
        theme.resultsBackgroundColor,
        MacosTheme.of(context).searchFieldTheme.resultsBackgroundColor,
      );
    });

    testWidgets('fills the rest of MacosTooltipTheme', (tester) async {
      await pump(
        tester,
        const MacosTooltipTheme(
          data: MacosTooltipThemeData(verticalOffset: 3.0),
          child: MacosTooltip(message: 'Tip', child: Text('Target')),
        ),
      );

      final context = tester.element(find.byType(MacosTooltip));
      expect(
        MacosTooltipTheme.of(context),
        MacosTheme.of(context).tooltipTheme.copyWith(verticalOffset: 3.0),
      );
      await tester.longPress(find.text('Target'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Tip'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
