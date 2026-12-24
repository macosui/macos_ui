import 'package:macos_ui/macos_ui.dart';

/// Which theme a [MacosApp] uses.
enum MacosThemeMode {
  /// Use the light or dark theme, depending on the system's appearance.
  system,

  /// Always use the light theme.
  light,

  /// Always use the dark theme.
  dark,
}
