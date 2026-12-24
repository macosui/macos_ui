import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

void main() {
  group('Textual MacosTimePicker', () {
    late MacosTimeOfDay selectedTime;

    Future<void> pumpTimePicker(
      WidgetTester tester,
      MacosTimeOfDay initialTime, {
      Locale locale = const Locale('en', 'US'),
      Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates,
    }) {
      return tester.pumpWidget(
        MacosApp(
          supportedLocales: [locale],
          localizationsDelegates: localizationsDelegates,
          home: Center(
            child: MacosTimePicker(
              style: TimePickerStyle.textual,
              initialTime: initialTime,
              onTimeChanged: (time) => selectedTime = time,
            ),
          ),
        ),
      );
    }

    void expectShown(String hour, String minute, String period) {
      final elements = find
          .byType(TimePickerFieldElement)
          .evaluate()
          .map((e) => (e.widget as TimePickerFieldElement).element)
          .toList();
      expect(elements, [hour, minute, period]);
    }

    Future<void> selectFieldAndIncrement(WidgetTester tester, int field) async {
      await tester.tap(find.byType(TimePickerFieldElement).at(field));
      await tester.pump();
      await tester.tap(
        find
            .descendant(
              of: find.byType(MacosTimePicker),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      await tester.pump();
    }

    testWidgets('shows midnight as 12 AM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 0, minute: 0));
      expectShown('12', '00', 'AM');
    });

    testWidgets('shows noon as 12 PM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 12, minute: 0));
      expectShown('12', '00', 'PM');
    });

    testWidgets('shows an afternoon time on a 12-hour clock', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 13, minute: 5));
      expectShown('1', '05', 'PM');
    });

    testWidgets('keeps a 12-hour clock in a 24-hour locale', (tester) async {
      await pumpTimePicker(
        tester,
        const MacosTimeOfDay(hour: 13, minute: 5),
        locale: const Locale('de'),
        localizationsDelegates: GlobalCupertinoLocalizations.delegates,
      );
      await tester.pumpAndSettle();
      expectShown('1', '05', 'PM');
    });

    testWidgets('incrementing the period turns AM into PM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 9, minute: 30));
      await selectFieldAndIncrement(tester, 2);
      expect(selectedTime, const MacosTimeOfDay(hour: 21, minute: 30));
      expectShown('9', '30', 'PM');
    });

    testWidgets('incrementing the hour from 11 goes to 12 PM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 11, minute: 0));
      await selectFieldAndIncrement(tester, 0);
      expect(selectedTime, const MacosTimeOfDay(hour: 12, minute: 0));
      expectShown('12', '00', 'PM');
    });

    testWidgets('incrementing the hour from 23 wraps to 0 AM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 23, minute: 0));
      await selectFieldAndIncrement(tester, 0);
      expect(selectedTime, const MacosTimeOfDay(hour: 0, minute: 0));
      expectShown('12', '00', 'AM');
    });
  });
}
