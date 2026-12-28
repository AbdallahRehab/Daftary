import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'screenshot_protection_service.dart';

/// The user's choice to allow screenshots of the app (024, amending 015
/// FR-020). Protected until they say otherwise, and whenever the choice
/// cannot be read.
@lazySingleton
class ScreenshotSetting {
  ScreenshotSetting(this._storage, this._protection);

  static const String storageKey = 'daftary.security.screenshotsAllowed';

  final FlutterSecureStorage _storage;
  final ScreenshotProtectionService _protection;

  Future<bool> areAllowed() async {
    try {
      return await _storage.read(key: storageKey) == 'true';
    } on Exception catch (e) {
      if (kDebugMode) debugPrint('ScreenshotSetting.areAllowed failed: $e');
      return false;
    }
  }

  /// Saves the choice first, so a failed save leaves the screen as it was.
  Future<void> setAllowed(bool allowed) async {
    if (allowed) {
      await _storage.write(key: storageKey, value: 'true');
      await _protection.disable();
    } else {
      await _storage.delete(key: storageKey);
      await _protection.enable();
    }
  }

  /// Startup: protection is already on; lift it if the user allowed
  /// screenshots.
  Future<void> applyAtStartup() async {
    if (await areAllowed()) await _protection.disable();
  }
}
