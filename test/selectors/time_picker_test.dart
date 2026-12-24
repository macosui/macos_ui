import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/selectors/graphical_time_picker_painter.dart';

void main() {
  group('Textual MacosTimePicker', () {
    MacosTimeOfDay? selectedTime;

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

    for (final key in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      testWidgets('${key.keyLabel} does nothing when no field is selected', (
        tester,
      ) async {
        await pumpTimePicker(tester, const MacosTimeOfDay(hour: 9, minute: 30));
        selectedTime = null;
        // Selecting a field focuses the picker. The second tap deselects it.
        await tester.tap(find.byType(TimePickerFieldElement).first);
        await tester.tap(find.byType(TimePickerFieldElement).first);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(selectedTime, isNull);
        expectShown('9', '30', 'AM');
      });

      testWidgets('${key.keyLabel} changes the period when it is selected', (
        tester,
      ) async {
        await pumpTimePicker(tester, const MacosTimeOfDay(hour: 9, minute: 30));
        await tester.tap(find.byType(TimePickerFieldElement).at(2));
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(selectedTime, const MacosTimeOfDay(hour: 21, minute: 30));
        expectShown('9', '30', 'PM');
      });
    }

    testWidgets('incrementing the hour from 23 wraps to 0 AM', (tester) async {
      await pumpTimePicker(tester, const MacosTimeOfDay(hour: 23, minute: 0));
      await selectFieldAndIncrement(tester, 0);
      expect(selectedTime, const MacosTimeOfDay(hour: 0, minute: 0));
      expectShown('12', '00', 'AM');
    });
  });

  group('MacosTimePicker clock', () {
    Widget picker(TimePickerStyle style) => MacosApp(
      home: Center(
        child: MacosTimePicker(
          style: style,
          initialTime: const MacosTimeOfDay(hour: 9, minute: 30),
          onTimeChanged: (_) {},
        ),
      ),
    );

    GraphicalTimePickerPainter clock(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<GraphicalTimePickerPainter>()
        .single;

    Future<void> expectTicking(WidgetTester tester) async {
      final before = clock(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(clock(tester), isNot(same(before)));
    }

    for (final style in [TimePickerStyle.graphical, TimePickerStyle.combined]) {
      // The test fails if a timer is still running when it ends.
      testWidgets('stops when the ${style.name} picker is removed', (
        tester,
      ) async {
        await tester.pumpWidget(picker(style));
        await expectTicking(tester);
        await tester.pumpWidget(const SizedBox());
      });

      testWidgets('starts when the style changes to ${style.name}', (
        tester,
      ) async {
        await tester.pumpWidget(picker(TimePickerStyle.textual));
        await tester.pumpWidget(picker(style));
        await expectTicking(tester);
      });

      testWidgets('stops when the style changes from ${style.name}', (
        tester,
      ) async {
        await tester.pumpWidget(picker(style));
        await tester.pumpWidget(picker(TimePickerStyle.textual));
        final before = tester.widget(find.byType(TimePickerFieldElement).first);
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.widget(find.byType(TimePickerFieldElement).first),
          same(before),
        );
      });
    }
  });
}
