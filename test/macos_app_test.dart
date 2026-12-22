import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

void main() {
  testWidgets('MacosApp provides CupertinoLocalizations', (tester) async {
    late CupertinoLocalizations? localizations;
    await tester.pumpWidget(
      MacosApp(
        home: Builder(
          builder: (context) {
            localizations = Localizations.of<CupertinoLocalizations>(
              context,
              CupertinoLocalizations,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(localizations, isNotNull);
  });

  group('MacosApp themeMode', () {
    const lightColor = Color(0xFF112233);
    const darkColor = Color(0xFF445566);
    late Color primaryColor;

    Future<void> pumpApp(WidgetTester tester, MacosThemeMode? themeMode) async {
      await tester.pumpWidget(
        MacosApp(
          themeMode: themeMode,
          theme: MacosThemeData.light().copyWith(primaryColor: lightColor),
          darkTheme: MacosThemeData.dark().copyWith(primaryColor: darkColor),
          home: Builder(
            builder: (context) {
              primaryColor = MacosTheme.of(context).primaryColor;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void setBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    for (final brightness in Brightness.values) {
      testWidgets('light uses theme in ${brightness.name} mode', (
        tester,
      ) async {
        setBrightness(tester, brightness);
        await pumpApp(tester, MacosThemeMode.light);
        expect(primaryColor, lightColor);
      });

      testWidgets('dark uses darkTheme in ${brightness.name} mode', (
        tester,
      ) async {
        setBrightness(tester, brightness);
        await pumpApp(tester, MacosThemeMode.dark);
        expect(primaryColor, darkColor);
      });
    }

    for (final themeMode in [MacosThemeMode.system, null]) {
      testWidgets('$themeMode follows the platform brightness', (tester) async {
        setBrightness(tester, Brightness.light);
        await pumpApp(tester, themeMode);
        expect(primaryColor, lightColor);

        setBrightness(tester, Brightness.dark);
        await tester.pumpAndSettle();
        expect(primaryColor, darkColor);

        setBrightness(tester, Brightness.light);
        await tester.pumpAndSettle();
        expect(primaryColor, lightColor);
      });

      testWidgets('$themeMode starts dark when the platform is dark', (
        tester,
      ) async {
        setBrightness(tester, Brightness.dark);
        await pumpApp(tester, themeMode);
        expect(primaryColor, darkColor);
      });
    }
  });
}
