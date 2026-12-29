import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/layout/line_divider.dart';

void main() {
  group('MacosDatePicker tests', () {
    testWidgets('Textual MacosDatePicker renders the expected initial date', (
      tester,
    ) async {
      final initialDate = DateTime.now().add(const Duration(days: 30));
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            disableWallpaperTinting: true,
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        onDateChanged: (date) {},
                        initialDate: initialDate,
                        style: DatePickerStyle.textual,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('/'), findsNWidgets(2));
      expect(find.text('${initialDate.year}'), findsOneWidget);
      if (initialDate.month == initialDate.day) {
        expect(find.text('${initialDate.day}'), findsNWidgets(2));
        expect(find.text('${initialDate.month}'), findsNWidgets(2));
      } else {
        expect(find.text('${initialDate.day}'), findsOneWidget);
        expect(find.text('${initialDate.month}'), findsOneWidget);
      }
    });

    testWidgets("Textual MacosDatePicker renders the today's date by default", (
      tester,
    ) async {
      final today = DateTime.now();
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            disableWallpaperTinting: true,
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        onDateChanged: (date) {},
                        style: DatePickerStyle.textual,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('/'), findsNWidgets(2));
      expect(find.text('${today.year}'), findsOneWidget);
      if (today.month == today.day) {
        expect(find.text('${today.day}'), findsNWidgets(2));
        expect(find.text('${today.month}'), findsNWidgets(2));
      } else {
        expect(find.text('${today.day}'), findsOneWidget);
        expect(find.text('${today.month}'), findsOneWidget);
      }
    });

    testWidgets(
      'Textual MacosDatePicker renders the date with respect to "dateFormat" property',
      (tester) async {
        renderWidget(String dateFormat) => MacosApp(
          home: MacosWindow(
            disableWallpaperTinting: true,
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        initialDate: DateTime.parse('2023-04-01'),
                        onDateChanged: (date) {},
                        dateFormat: dateFormat,
                        style: DatePickerStyle.textual,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );

        getNthTextFromWidget(int index) =>
            (find.byType(Text).at(index).evaluate().first.widget as Text).data
                as String;

        await tester.pumpWidget(renderWidget('dd.mm.yyyy'));
        String firstDateElement = getNthTextFromWidget(0);
        expect(firstDateElement, '01');
        String secondDateElement = getNthTextFromWidget(1);
        expect(secondDateElement, '.');
        String thirdDateElement = getNthTextFromWidget(2);
        expect(thirdDateElement, '04');
        String fourthDateElement = getNthTextFromWidget(3);
        expect(fourthDateElement, '.');
        String fifthDateElement = getNthTextFromWidget(4);
        expect(fifthDateElement, '2023');

        await tester.pumpWidget(renderWidget('yyyy-m-d'));
        firstDateElement = getNthTextFromWidget(0);
        expect(firstDateElement, '2023');
        secondDateElement = getNthTextFromWidget(1);
        expect(secondDateElement, '-');
        thirdDateElement = getNthTextFromWidget(2);
        expect(thirdDateElement, '4');
        fourthDateElement = getNthTextFromWidget(3);
        expect(fourthDateElement, '-');
        fifthDateElement = getNthTextFromWidget(4);
        expect(fifthDateElement, '1');
      },
    );

    testWidgets('Can select the date field element and change the value', (
      tester,
    ) async {
      final today = DateTime.now();
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(onDateChanged: (date) {}),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      int day = today.day;
      final dayFieldElement = find.text('${today.day}').first;
      final upCaretControl = find.byType(CustomPaint).first;
      final downCaretControl = find.byType(CustomPaint).last;
      await tester.tap(dayFieldElement);
      await tester.pumpAndSettle();
      await tester.tap(upCaretControl);
      await tester.pumpAndSettle();
      day++;
      expect(day, today.day + 1);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      day--;
      expect(day, today.day);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      day--;
      expect(day, today.day - 1);
    });

    testWidgets('Can select the month field element and change the value', (
      tester,
    ) async {
      final today = DateTime.now();
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(onDateChanged: (date) {}),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      int month = today.month;
      final monthFieldElement = find.text('${today.month}').first;
      final upCaretControl = find.byType(CustomPaint).first;
      final downCaretControl = find.byType(CustomPaint).last;
      await tester.tap(monthFieldElement);
      await tester.pumpAndSettle();
      await tester.tap(upCaretControl);
      await tester.pumpAndSettle();
      month++;
      expect(month, today.month + 1);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      month--;
      expect(month, today.month);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      month--;
      expect(month, today.month - 1);
    });

    testWidgets('Can select the month field element and change the value', (
      tester,
    ) async {
      final today = DateTime.now();
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(onDateChanged: (date) {}),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      int year = today.year;
      final yearFieldElement = find.text('${today.year}');
      final upCaretControl = find.byType(CustomPaint).first;
      final downCaretControl = find.byType(CustomPaint).last;
      await tester.tap(yearFieldElement);
      await tester.pumpAndSettle();
      await tester.tap(upCaretControl);
      await tester.pumpAndSettle();
      year++;
      expect(year, today.year + 1);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      year--;
      expect(year, today.year);
      await tester.tap(downCaretControl);
      await tester.pumpAndSettle();
      year--;
      expect(year, today.year - 1);
    });

    testWidgets('The selected calendar day matches the expected value', (
      tester,
    ) async {
      final today = DateTime.now();
      int selectedDay = 0;
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        onDateChanged: (date) {
                          selectedDay = date.day;
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      int dayToFind = today.day == 21 ? 22 : 21;
      final dayToSelect = find.text(dayToFind.toString());
      await tester.tap(dayToSelect);
      await tester.pumpAndSettle();
      expect(selectedDay, dayToFind);
    });

    group('Can change the month by clicking the calendar view controls', () {
      late DateTime selectedDate;

      Future<void> pumpDatePicker(WidgetTester tester, DateTime initialDate) {
        return tester.pumpWidget(
          MacosApp(
            home: MacosWindow(
              child: MacosScaffold(
                children: [
                  ContentArea(
                    builder: (context, _) {
                      return Center(
                        child: MacosDatePicker(
                          initialDate: initialDate,
                          onDateChanged: (date) => selectedDate = date,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      }

      Future<void> tapLeftControl(WidgetTester tester) async {
        await tester.tap(find.byType(MacosIcon).first);
        await tester.pumpAndSettle();
      }

      Future<void> tapRightControl(WidgetTester tester) async {
        await tester.tap(find.byType(MacosIcon).last);
        await tester.pumpAndSettle();
      }

      testWidgets('within a year', (tester) async {
        await pumpDatePicker(tester, DateTime(2024, 6, 15));

        await tapLeftControl(tester);
        expect(selectedDate, DateTime(2024, 5));
        await tapRightControl(tester);
        expect(selectedDate, DateTime(2024, 6));
        await tapRightControl(tester);
        expect(selectedDate, DateTime(2024, 7));
      });

      testWidgets('from January to December and back', (tester) async {
        await pumpDatePicker(tester, DateTime(2024, 1, 31));

        await tapLeftControl(tester);
        expect(selectedDate, DateTime(2023, 12));
        await tapRightControl(tester);
        expect(selectedDate, DateTime(2024));
      });

      testWidgets('from December to January and back', (tester) async {
        await pumpDatePicker(tester, DateTime(2024, 12, 31));

        await tapRightControl(tester);
        expect(selectedDate, DateTime(2025));
        await tapLeftControl(tester);
        expect(selectedDate, DateTime(2024, 12));
      });
    });

    testWidgets(
      'Graphical MacosDatePicker renders abbreviations based on "weekdayAbbreviations" and "monthAbbreviations" properties',
      (tester) async {
        await tester.pumpWidget(
          MacosApp(
            home: MacosWindow(
              child: MacosScaffold(
                children: [
                  ContentArea(
                    builder: (context, _) {
                      return Center(
                        child: MacosDatePicker(
                          initialDate: DateTime.parse('2023-04-01'),
                          onDateChanged: (date) {},
                          weekdayAbbreviations: const [
                            'Nd',
                            'Po',
                            'Wt',
                            'Śr',
                            'Cz',
                            'Pt',
                            'So',
                          ],
                          monthAbbreviations: const [
                            'Sty',
                            'Lut',
                            'Mar',
                            'Kwi',
                            'Maj',
                            'Cze',
                            'Lip',
                            'Sie',
                            'Wrz',
                            'Paź',
                            'Lis',
                            'Gru',
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Kwi 2023'), findsOneWidget);
        expect(find.text('Nd'), findsOneWidget);
        expect(find.text('Po'), findsOneWidget);
        expect(find.text('Wt'), findsOneWidget);
        expect(find.text('Śr'), findsOneWidget);
        expect(find.text('Cz'), findsOneWidget);
        expect(find.text('Pt'), findsOneWidget);
        expect(find.text('So'), findsOneWidget);
      },
    );
  });

  testWidgets(
    'Graphical MacosDatePicker with "startWeekOnMonday" set to true shows Monday as the first day of the week',
    (tester) async {
      await tester.pumpWidget(
        MacosApp(
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        startWeekOnMonday: true,
                        initialDate: DateTime.parse('2023-04-01'),
                        onDateChanged: (date) {},
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      final dayHeadersRow = find.byType(GridView).first;
      final dayHeaders = find.descendant(
        of: dayHeadersRow,
        matching: find.byType(Text),
      );
      final firstWeekday = dayHeaders.first;
      final firstWeekdayText =
          (firstWeekday.evaluate().first.widget as Text).data;
      await tester.pumpAndSettle();

      expect(firstWeekdayText, 'Mo');

      final calendarGrid = find.byType(GridView).last;
      final dayOffsetWidgets = find.descendant(
        of: calendarGrid,
        matching: find.byType(SizedBox),
      );
      final dayOffset = dayOffsetWidgets.evaluate().length;

      expect(dayOffset, 5);
    },
  );

  // No date data for `en_PL`: Sunday is first unless "startWeekOnMonday" is set.
  testWidgets(
    'Graphical MacosDatePicker still needs "startWeekOnMonday" to show Monday as the first day of the week, even when the locale is set to something other than "en_US"',
    (tester) async {
      await tester.pumpWidget(
        MacosApp(
          supportedLocales: const [Locale('en', 'PL')],
          home: MacosWindow(
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePicker(
                        startWeekOnMonday: true,
                        initialDate: DateTime.parse('2023-04-01'),
                        onDateChanged: (date) {},
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      final dayHeadersRow = find.byType(GridView).first;
      final dayHeaders = find.descendant(
        of: dayHeadersRow,
        matching: find.byType(Text),
      );
      final firstWeekday = dayHeaders.first;
      final firstWeekdayText =
          (firstWeekday.evaluate().first.widget as Text).data;
      await tester.pumpAndSettle();

      expect(firstWeekdayText, 'Mo');
    },
  );

  testWidgets(
    'Graphical MacosDatePicker takes a missing "monthViewHeaderDividerColor" from the MacosTheme',
    (tester) async {
      const dividerColor = Color(0xFF123456);
      const color = Color(0xFF654321);
      await tester.pumpWidget(
        MacosApp(
          theme: MacosThemeData(
            datePickerTheme: MacosDatePickerThemeData(
              monthViewHeaderDividerColor: dividerColor,
            ),
          ),
          home: MacosWindow(
            disableWallpaperTinting: true,
            child: MacosScaffold(
              children: [
                ContentArea(
                  builder: (context, _) {
                    return Center(
                      child: MacosDatePickerTheme(
                        data: MacosDatePickerThemeData(
                          backgroundColor: color,
                          selectedElementColor: color,
                          selectedElementTextColor: color,
                          caretColor: color,
                          caretControlsBackgroundColor: color,
                          caretControlsSeparatorColor: color,
                          monthViewControlsColor: color,
                          monthViewHeaderColor: color,
                          monthViewSelectedDateColor: color,
                          monthViewSelectedDateTextColor: color,
                          monthViewCurrentDateColor: color,
                          monthViewWeekdayHeaderColor: color,
                          monthViewDateColor: color,
                          shadowColor: color,
                        ),
                        child: MacosDatePicker(
                          onDateChanged: (date) {},
                          style: DatePickerStyle.graphical,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final divider = tester.widget<LineDivider>(
        find.descendant(
          of: find.byType(MacosDatePicker),
          matching: find.byType(LineDivider),
        ),
      );
      expect(divider.color, dividerColor);
    },
  );

  group('Textual MacosDatePicker keeps the day inside the month', () {
    // The order of the fields in the default date format.
    const month = 0;
    const year = 2;

    Future<List<DateTime>> changeField(
      WidgetTester tester, {
      required DateTime from,
      required int field,
      required LogicalKeyboardKey key,
      int times = 1,
    }) async {
      final dates = <DateTime>[];
      await tester.pumpWidget(
        MacosApp(
          home: Center(
            child: MacosDatePicker(
              style: DatePickerStyle.textual,
              initialDate: from,
              onDateChanged: dates.add,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(DatePickerFieldElement).at(field));
      await tester.pump();
      for (var i = 0; i < times; i++) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      return dates;
    }

    void expectShown(DateTime date) {
      final elements = find
          .byType(DatePickerFieldElement)
          .evaluate()
          .map((e) => (e.widget as DatePickerFieldElement).element)
          .toList();
      expect(elements, ['${date.month}', '${date.day}', '${date.year}']);
    }

    testWidgets('when incrementing the month', (tester) async {
      final dates = await changeField(
        tester,
        from: DateTime(2023, 1, 31),
        field: month,
        key: LogicalKeyboardKey.arrowUp,
        times: 2,
      );
      expect(dates, [DateTime(2023, 2, 28), DateTime(2023, 3, 28)]);
      expectShown(DateTime(2023, 3, 28));
    });

    testWidgets('when decrementing the month', (tester) async {
      final dates = await changeField(
        tester,
        from: DateTime(2024, 3, 31),
        field: month,
        key: LogicalKeyboardKey.arrowDown,
      );
      expect(dates, [DateTime(2024, 2, 29)]);
      expectShown(DateTime(2024, 2, 29));
    });

    testWidgets('when incrementing the year from February 29', (tester) async {
      final dates = await changeField(
        tester,
        from: DateTime(2024, 2, 29),
        field: year,
        key: LogicalKeyboardKey.arrowUp,
      );
      expect(dates, [DateTime(2025, 2, 28)]);
      expectShown(DateTime(2025, 2, 28));
    });

    testWidgets('when decrementing the year from February 29', (tester) async {
      final dates = await changeField(
        tester,
        from: DateTime(2024, 2, 29),
        field: year,
        key: LogicalKeyboardKey.arrowDown,
      );
      expect(dates, [DateTime(2023, 2, 28)]);
      expectShown(DateTime(2023, 2, 28));
    });
  });

  group('MacosDatePicker day grid', () {
    for (final (month, startWeekOnMonday) in [
      (10, true),
      (10, false),
      (4, true),
      (4, false),
      (5, true),
      (5, false),
    ]) {
      testWidgets('shows each day of 2023-$month once under its weekday when '
          '"startWeekOnMonday" is $startWeekOnMonday', (tester) async {
        const abbreviations = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
        await tester.pumpWidget(
          MacosApp(
            home: Center(
              child: MacosDatePicker(
                style: DatePickerStyle.graphical,
                startWeekOnMonday: startWeekOnMonday,
                initialDate: DateTime(2023, month),
                onDateChanged: (date) {},
              ),
            ),
          ),
        );

        final headers = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(GridView).first,
                matching: find.byType(Text),
              ),
            )
            .map((text) => text.data)
            .toList();
        final dayGrid = find.byType(GridView).last;
        final children =
            (tester.widget<GridView>(dayGrid).childrenDelegate
                    as SliverChildListDelegate)
                .children;
        final daysInMonth = DateTime(2023, month + 1, 0).day;

        for (var day = 1; day <= daysInMonth; day++) {
          final dayText = find.descendant(
            of: dayGrid,
            matching: find.text('$day'),
          );
          expect(dayText, findsOneWidget, reason: 'day $day');
          final cell = tester.widget(
            find
                .ancestor(of: dayText, matching: find.byType(GestureDetector))
                .first,
          );
          final column = children.indexOf(cell) % 7;
          expect(
            headers[column],
            abbreviations[DateTime(2023, month, day).weekday % 7],
            reason: 'day $day',
          );
        }
      });
    }
  });

  group('MacosDatePicker with global localizations', () {
    Future<void> pumpDatePicker(
      WidgetTester tester,
      Locale locale, {
      bool? startWeekOnMonday,
    }) async {
      await tester.pumpWidget(
        MacosApp(
          supportedLocales: [locale],
          localizationsDelegates: GlobalCupertinoLocalizations.delegates,
          home: Center(
            child: MacosDatePicker(
              style: DatePickerStyle.graphical,
              startWeekOnMonday: startWeekOnMonday,
              // October 2023 starts on a Sunday.
              initialDate: DateTime(2023, 10, 15),
              onDateChanged: (date) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final startWeekOnMonday in [null, true]) {
      testWidgets('starts the week on Monday in "de" when "startWeekOnMonday" '
          'is $startWeekOnMonday', (tester) async {
        await pumpDatePicker(
          tester,
          const Locale('de'),
          startWeekOnMonday: startWeekOnMonday,
        );

        final firstHeader = tester.widget<Text>(
          find
              .descendant(
                of: find.byType(GridView).first,
                matching: find.byType(Text),
              )
              .first,
        );
        expect(firstHeader.data, 'Mo');

        final emptyCells = find.descendant(
          of: find.byType(GridView).last,
          matching: find.byType(SizedBox),
        );
        expect(emptyCells, findsNWidgets(6));
      });
    }

    for (final (locale, days) in const [
      (Locale('ar'), ['1', '15', '31']),
      (Locale('ar', 'EG'), ['١', '١٥', '٣١']),
    ]) {
      testWidgets('shows day numbers with the digits of $locale', (
        tester,
      ) async {
        await pumpDatePicker(tester, locale);

        for (final day in days) {
          expect(
            find.descendant(
              of: find.byType(GridView).last,
              matching: find.text(day),
            ),
            findsOneWidget,
          );
        }
      });
    }
  });

  group('MacosDatePicker', () {
    Future<List<DateTime>> pumpDatePicker(
      WidgetTester tester, {
      required DatePickerStyle style,
      MacosDatePickerThemeData? datePickerTheme,
    }) async {
      final dates = <DateTime>[];
      await tester.pumpWidget(
        MacosApp(
          theme: MacosThemeData(datePickerTheme: datePickerTheme),
          themeMode: MacosThemeMode.light,
          home: Center(
            child: MacosDatePicker(
              style: style,
              initialDate: DateTime(2023, 5, 10),
              onDateChanged: dates.add,
            ),
          ),
        ),
      );
      return dates;
    }

    testWidgets('selects only the day when a calendar day is tapped', (
      tester,
    ) async {
      final dates = await pumpDatePicker(
        tester,
        style: DatePickerStyle.combined,
      );

      // The month is the first field in the default date format.
      await tester.tap(find.byType(DatePickerFieldElement).first);
      await tester.pump();
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);

      expect(dates, [DateTime(2023, 5, 20), DateTime(2023, 5, 21)]);
    });

    testWidgets('responds to the arrow keys after a calendar day is tapped', (
      tester,
    ) async {
      final dates = await pumpDatePicker(
        tester,
        style: DatePickerStyle.combined,
      );

      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);

      expect(dates, [DateTime(2023, 5, 20), DateTime(2023, 5, 21)]);
    });

    testWidgets('ignores the arrow keys when no field is selected', (
      tester,
    ) async {
      final dates = await pumpDatePicker(
        tester,
        style: DatePickerStyle.textual,
      );
      final day = find.byType(DatePickerFieldElement).at(1);

      await tester.tap(day);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(dates, [DateTime(2023, 5, 11)]);

      // Tapping the selected field again deselects it.
      await tester.tap(day);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(dates, [DateTime(2023, 5, 11)]);
    });

    testWidgets('uses the text colors of the month view', (tester) async {
      const headerColor = Color(0xFF110000);
      const dateColor = Color(0xFF220000);
      const selectedDateTextColor = Color(0xFF330000);
      await pumpDatePicker(
        tester,
        style: DatePickerStyle.graphical,
        datePickerTheme: MacosDatePickerThemeData(
          monthViewHeaderColor: headerColor,
          monthViewDateColor: dateColor,
          monthViewSelectedDateTextColor: selectedDateTextColor,
        ),
      );

      Color? colorOf(String text) =>
          tester.widget<Text>(find.text(text)).style?.color;
      expect(colorOf('May 2023'), headerColor);
      expect(colorOf('12'), dateColor);
      expect(colorOf('10'), selectedDateTextColor);
    });

    testWidgets('takes its default text color from the typography', (
      tester,
    ) async {
      const color = Color(0xFF112233);
      await tester.pumpWidget(
        MacosApp(
          theme: MacosThemeData.light().copyWith(
            typography: MacosTypography(color: color),
          ),
          themeMode: MacosThemeMode.light,
          home: Center(
            child: MacosDatePicker(
              style: DatePickerStyle.graphical,
              initialDate: DateTime(2023, 5, 10),
              onDateChanged: (_) {},
            ),
          ),
        ),
      );

      for (final text in ['May 2023', '10', '12']) {
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        expect(paragraph.text.style?.color, color);
      }
    });

    testWidgets('does not take the focus when its style changes', (
      tester,
    ) async {
      final otherFocusNode = FocusNode();
      addTearDown(otherFocusNode.dispose);

      Future<void> pumpWithStyle(DatePickerStyle style) {
        return tester.pumpWidget(
          MacosApp(
            home: Column(
              children: [
                Focus(focusNode: otherFocusNode, child: const SizedBox()),
                MacosDatePicker(
                  style: style,
                  initialDate: DateTime(2023, 5, 10),
                  onDateChanged: (_) {},
                ),
              ],
            ),
          ),
        );
      }

      await pumpWithStyle(DatePickerStyle.graphical);
      await tester.tap(find.text('20'));
      otherFocusNode.requestFocus();
      await tester.pump();
      expect(otherFocusNode.hasFocus, isTrue);

      await pumpWithStyle(DatePickerStyle.combined);
      await tester.pump();
      expect(otherFocusNode.hasFocus, isTrue);
    });
  });
}
