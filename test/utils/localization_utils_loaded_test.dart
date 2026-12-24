import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/utils/localization_utils.dart';

void main() {
  for (final (locale, firstDay, seven, five) in const [
    (Locale('en', 'US'), 0, '7', '05'),
    (Locale('de'), 1, '7', '05'),
    (Locale('ar'), 6, '7', '05'),
    (Locale('ar', 'EG'), 6, '٧', '٠٥'),
  ]) {
    testWidgets('uses the first day of the week and digits of $locale', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MacosApp(
          supportedLocales: [locale],
          localizationsDelegates: GlobalCupertinoLocalizations.delegates,
          home: Builder(
            builder: (builderContext) {
              context = builderContext;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(Localizations.localeOf(context), locale);
      expect(firstDayOfWeekIndexOf(context), firstDay);
      expect(formatNumber(context, 7), seven);
      expect(formatNumber(context, 5, pattern: '00'), five);
    });
  }
}
