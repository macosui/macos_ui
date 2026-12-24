import 'package:flutter/foundation.dart';
import 'package:macos_ui/macos_ui.dart';

class AppTheme extends ChangeNotifier {
  MacosThemeMode _mode = MacosThemeMode.system;
  MacosThemeMode get mode => _mode;
  set mode(MacosThemeMode mode) {
    _mode = mode;
    notifyListeners();
  }
}
