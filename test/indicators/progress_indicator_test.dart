import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

/// Matches a widget that calls [method] with a paint of the given [color].
///
/// [Paint] stores colors with less precision than [Color], so they are compared
/// as 32 bit values.
PaintPattern _paintsColor(Symbol method, Color color) {
  return paints..something((methodName, arguments) {
    if (methodName != method) return false;
    final paint = arguments.last as Paint;
    return paint.color.toARGB32() == color.toARGB32();
  });
}

void main() {
  testWidgets('ProgressBar debugFillProperties', (tester) async {
    final builder = DiagnosticPropertiesBuilder();
    const ProgressBar(value: 50).debugFillProperties(builder);

    final description = builder.properties
        .where((node) => !node.isFiltered(DiagnosticLevel.info))
        .map((node) => node.toString())
        .toList();

    expect(description, [
      'value: 50.0',
      'height: 4.5',
      'trackColor: null',
      'backgroundColor: null',
      'semanticLabel: null',
    ]);
  });

  testWidgets('ProgressCircle debugFillProperties', (tester) async {
    final builder = DiagnosticPropertiesBuilder();
    const ProgressCircle(value: 50).debugFillProperties(builder);

    final description = builder.properties
        .where((node) => !node.isFiltered(DiagnosticLevel.info))
        .map((node) => node.toString())
        .toList();

    expect(description, [
      'value: 50.0',
      'radius: 10.0',
      'innerColor: null',
      'borderColor: null',
      'semanticLabel: null',
    ]);
  });

  group('indeterminate ProgressCircle', () {
    // The spinner reuses one Paint for all its ticks, so the recorded color has
    // the alpha of the last tick, which is 147.
    const tickColors = {
      Brightness.light: Color.fromARGB(147, 60, 60, 68),
      Brightness.dark: Color.fromARGB(147, 235, 235, 245),
    };

    void setPlatformBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    for (final platform in Brightness.values) {
      for (final theme in Brightness.values) {
        testWidgets('is visible in a ${theme.name} theme when the platform is '
            '${platform.name}', (tester) async {
          setPlatformBrightness(tester, platform);
          await tester.pumpWidget(
            MacosApp(
              themeMode: theme == Brightness.dark
                  ? MacosThemeMode.dark
                  : MacosThemeMode.light,
              home: const Center(child: ProgressCircle()),
            ),
          );

          expect(
            find.byType(ProgressCircle),
            _paintsColor(#drawRRect, tickColors[theme]!),
          );
        });
      }
    }

    testWidgets('follows the nearest MacosTheme and stays gray', (
      tester,
    ) async {
      Future<void> pumpCircle(Brightness brightness) {
        return tester.pumpWidget(
          MacosApp(
            themeMode: MacosThemeMode.light,
            home: MacosTheme(
              data: MacosThemeData(
                brightness: brightness,
                primaryColor: MacosColors.systemRedColor,
                accentColor: AccentColor.red,
              ),
              child: const Center(child: ProgressCircle()),
            ),
          ),
        );
      }

      for (final brightness in [Brightness.dark, Brightness.light]) {
        await pumpCircle(brightness);
        expect(
          find.byType(ProgressCircle),
          _paintsColor(#drawRRect, tickColors[brightness]!),
        );
      }
    });
  });

  testWidgets('determinate ProgressCircle uses the innerColor passed to it', (
    tester,
  ) async {
    const innerColor = Color(0xFF112233);

    for (final themeMode in [MacosThemeMode.light, MacosThemeMode.dark]) {
      await tester.pumpWidget(
        MacosApp(
          themeMode: themeMode,
          home: const Center(
            child: ProgressCircle(value: 50, innerColor: innerColor),
          ),
        ),
      );

      expect(find.byType(ProgressCircle), _paintsColor(#drawArc, innerColor));
    }
  });
}
