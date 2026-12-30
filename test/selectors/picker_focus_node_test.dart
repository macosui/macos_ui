import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macos_ui/macos_ui.dart';

void main() {
  Future<void> expectDisposesFocusNodes(
    WidgetTester tester,
    Widget picker,
  ) async {
    final nodes = <FocusNode>{};
    void onEvent(ObjectEvent event) {
      if (event.object case final FocusNode node when node is! FocusScopeNode) {
        if (event is ObjectCreated) nodes.add(node);
        if (event is ObjectDisposed) nodes.remove(node);
      }
    }

    FlutterMemoryAllocations.instance.addListener(onEvent);
    addTearDown(
      () => FlutterMemoryAllocations.instance.removeListener(onEvent),
    );

    await tester.pumpWidget(MacosApp(home: Center(child: picker)));
    expect(nodes, isNotEmpty);

    await tester.pumpWidget(const SizedBox());
    expect(nodes, isEmpty);
  }

  testWidgets('MacosDatePicker disposes its focus node', (tester) async {
    await expectDisposesFocusNodes(
      tester,
      MacosDatePicker(onDateChanged: (_) {}),
    );
  });

  testWidgets('MacosTimePicker disposes its focus node', (tester) async {
    await expectDisposesFocusNodes(
      tester,
      MacosTimePicker(onTimeChanged: (_) {}),
    );
  });
}
