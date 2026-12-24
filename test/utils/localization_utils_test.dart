import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/utils/localization_utils.dart';

// No global localizations here: loading date data is global to the process, and
// these tests rely on it not being loaded.
void main() {
  for (final locale in const [Locale('en', 'US'), Locale('en', 'PL')]) {
    group('in $locale without date data', () {
      Future<BuildContext> pumpContext(WidgetTester tester) async {
        late BuildContext result;
        await tester.pumpWidget(
          MacosApp(
            supportedLocales: [locale],
            home: Builder(
              builder: (context) {
                result = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        return result;
      }

      testWidgets('firstDayOfWeekIndexOf returns Sunday', (tester) async {
        final context = await pumpContext(tester);
        expect(Localizations.localeOf(context), locale);
        expect(firstDayOfWeekIndexOf(context), 0);
      });

      testWidgets('formatNumber formats and pads the value', (tester) async {
        final context = await pumpContext(tester);
        expect(formatNumber(context, 7), '7');
        expect(formatNumber(context, 5, pattern: '00'), '05');
      });
    });
  }
}
