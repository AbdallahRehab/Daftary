import 'package:daftary/core/security/screenshot_setting.dart';
import 'package:flutter_test/flutter_test.dart';

/// [ScreenshotSetting] in memory, for pages that only need it to exist.
class FakeScreenshotSetting extends Fake implements ScreenshotSetting {
  bool allowed = false;

  @override
  Future<bool> areAllowed() async => allowed;

  @override
  Future<void> setAllowed(bool allowed) async => this.allowed = allowed;
}
