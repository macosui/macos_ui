import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

void main() {
  // The sidebar is sized the same way on every platform.
  const platforms = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.iOS,
  });

  Future<void> pump(
    WidgetTester tester,
    List<SidebarItem> items, {
    SidebarItemSize itemSize = SidebarItemSize.medium,
  }) async {
    await tester.pumpWidget(
      MacosApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 200,
            height: 400,
            child: SidebarItems(
              items: items,
              itemSize: itemSize,
              currentIndex: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // The box of the sidebar item showing the given label.
  Finder itemBox(String label) => find
      .ancestor(of: find.text(label), matching: find.byType(Container))
      .first;

  group('SidebarItems', () {
    for (final size in SidebarItemSize.values) {
      testWidgets(
        '${size.name} items are 2 shorter than their nominal height',
        (tester) async {
          await pump(tester, const [
            SidebarItem(label: Text('Item')),
          ], itemSize: size);

          expect(tester.getSize(itemBox('Item')).height, size.height - 2.0);
        },
        variant: platforms,
      );
    }

    testWidgets('insets the children of a disclosure item by 22', (
      tester,
    ) async {
      await pump(tester, const [
        SidebarItem(
          label: Text('Parent'),
          expandDisclosureItems: true,
          disclosureItems: [SidebarItem(label: Text('Child'))],
        ),
      ]);

      expect(
        tester.getTopLeft(itemBox('Child')).dx -
            tester.getTopLeft(itemBox('Parent')).dx,
        22.0,
      );
    }, variant: platforms);

    testWidgets('insets the children of a disclosure section by 22', (
      tester,
    ) async {
      await pump(tester, const [
        SidebarItem(
          section: true,
          label: Text('Section'),
          expandDisclosureItems: true,
          disclosureItems: [SidebarItem(label: Text('Child'))],
        ),
      ]);

      expect(
        tester.getTopLeft(itemBox('Child')).dx -
            tester.getTopLeft(itemBox('Section')).dx,
        22.0,
      );
    }, variant: platforms);
  });
}
