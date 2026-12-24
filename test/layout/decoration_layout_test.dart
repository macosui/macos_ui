import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:macos_ui/src/layout/wallpaper_tinting_settings/global_wallpaper_tinting_settings.dart';

void main() {
  Widget wrap(Widget child, {Brightness brightness = Brightness.light}) {
    return MacosApp(
      theme: MacosThemeData(brightness: brightness),
      home: Center(child: child),
    );
  }

  for (final (brightness, inset) in [
    (Brightness.light, 1.5),
    (Brightness.dark, 0.0),
  ]) {
    testWidgets('MacosColorWell insets its color by its border in '
        '${brightness.name} mode', (tester) async {
      await tester.pumpWidget(
        wrap(MacosColorWell(onColorSelected: (_) {}), brightness: brightness),
      );

      final colorWell = find.byType(MacosColorWell);
      final outerBox = find
          .descendant(of: colorWell, matching: find.byType(ColoredBox))
          .first;
      expect(tester.getSize(colorWell), const Size(44.0, 23.0));
      expect(
        tester.getRect(outerBox),
        tester.getRect(colorWell).deflate(inset),
      );
    });
  }

  for (final (brightness, inset) in [
    (Brightness.light, 0.5),
    (Brightness.dark, 0.7),
  ]) {
    testWidgets('MacosCheckbox insets its checkmark by its border in '
        '${brightness.name} mode', (tester) async {
      await tester.pumpWidget(
        wrap(
          MacosCheckbox(value: true, onChanged: (_) {}),
          brightness: brightness,
        ),
      );

      final checkbox = find.byType(MacosCheckbox);
      final contents = find.descendant(
        of: checkbox,
        matching: find.byType(Stack),
      );
      expect(
        tester.getRect(contents),
        rectMoreOrLessEquals(tester.getRect(checkbox).deflate(inset)),
      );
    });
  }

  testWidgets('MacosOverlayFilter insets its child by its border', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const MacosOverlayFilter(
          borderRadius: BorderRadius.zero,
          child: SizedBox(width: 50.0, height: 20.0),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(MacosOverlayFilter)),
      const Size(52.0, 22.0),
    );
  });

  testWidgets('MacosTextField insets its text by its border only while '
      'unfocused', (tester) async {
    const border = 2.0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 200.0,
          child: MacosTextField(
            focusNode: focusNode,
            decoration: BoxDecoration(border: Border.all(width: border)),
            focusedDecoration: null,
          ),
        ),
      ),
    );

    double textInset() =>
        tester.getTopLeft(find.byType(EditableText)).dx -
        tester.getTopLeft(find.byType(MacosTextField)).dx;

    final unfocusedInset = textInset();
    focusNode.requestFocus();
    await tester.pumpAndSettle();

    expect(focusNode.hasFocus, isTrue);
    expect(unfocusedInset - textInset(), border);
  });

  testWidgets('WallpaperTintedArea without a child fills its parent when '
      'tinting is disabled', (tester) async {
    GlobalWallpaperTintingSettings.disableWallpaperTinting();
    addTearDown(GlobalWallpaperTintingSettings.allowWallpaperTinting);
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 120.0,
          height: 80.0,
          child: Center(
            child: WallpaperTintedArea(backgroundColor: MacosColors.white),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(WallpaperTintedArea)),
      const Size(120.0, 80.0),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
