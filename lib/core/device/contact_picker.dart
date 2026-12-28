import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

import '../security/app_lifecycle_observer.dart';

/// One name and number the user picked. Either may be empty.
typedef PickedContact = ({String name, String phoneNumber});

/// The phone's own contact list, opened for the user to pick one number
/// (024). The app gets that one contact and asks for no contacts permission
/// (`ContactPlugin.kt`, `ContactPlugin.swift`).
///
/// The list runs as an app-initiated external activity, so App Lock does not
/// greet the user on the way back (015 FR-010).
@lazySingleton
class ContactPicker {
  const ContactPicker(this._lifecycle);

  static const MethodChannel channel = MethodChannel(
    'com.daftary.daftary/contacts',
  );

  final AppLifecycleObserver _lifecycle;

  /// The picked contact, or `null` when the user picked none. Throws a
  /// [PlatformException] when the list cannot be opened.
  Future<PickedContact?> pick() async {
    final Map<String, String>? result;
    try {
      result = await _lifecycle.runExternalActivity(
        () => channel.invokeMapMethod<String, String>('pick'),
      );
    } on MissingPluginException {
      throw PlatformException(code: 'unavailable');
    }
    if (result == null) return null;
    return (
      name: (result['name'] ?? '').trim(),
      phoneNumber: (result['phone'] ?? '').trim(),
    );
  }
}
