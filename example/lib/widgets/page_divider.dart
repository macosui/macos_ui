import 'package:flutter/widgets.dart';
import 'package:macos_ui/macos_ui.dart';

/// A horizontal line that separates the sections of a gallery page.
class PageDivider extends StatelessWidget {
  /// Creates a [PageDivider].
  const PageDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 16,
      child: Center(
        child: SizedBox(
          width: double.infinity,
          height: 1,
          child: ColoredBox(color: MacosTheme.of(context).dividerColor),
        ),
      ),
    );
  }
}
