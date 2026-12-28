import 'dart:io';

/// Whether the glass effect starts on for someone who never chose (024).
/// Off on Android: the blur costs frames on the mid-range phones most of
/// its users have. Anyone can still turn it on in Settings.
bool get glassOnByDefault => !Platform.isAndroid;
