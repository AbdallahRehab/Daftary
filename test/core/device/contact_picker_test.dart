import 'package:daftary/core/device/contact_picker.dart';
import 'package:daftary/core/security/app_lifecycle_observer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Lifecycle extends Fake implements AppLifecycleObserver {
  int runs = 0;

  @override
  Future<T> runExternalActivity<T>(Future<T> Function() action) {
    runs++;
    return action();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late _Lifecycle lifecycle;

  setUp(() => lifecycle = _Lifecycle());
  tearDown(
    () => messenger.setMockMethodCallHandler(ContactPicker.channel, null),
  );

  void answer(Object? Function() reply) => messenger.setMockMethodCallHandler(
    ContactPicker.channel,
    (call) async => reply(),
  );

  test('returns the picked name and number, trimmed, without waking App '
      'Lock', () async {
    answer(() => {'name': ' Mona ', 'phone': '010 1234 5678'});
    expect(await ContactPicker(lifecycle).pick(), (
      name: 'Mona',
      phoneNumber: '010 1234 5678',
    ));
    expect(lifecycle.runs, 1);
  });

  test('null when nothing was picked', () async {
    answer(() => null);
    expect(await ContactPicker(lifecycle).pick(), isNull);
  });

  test('a platform without the list is a PlatformException', () {
    expect(
      ContactPicker(lifecycle).pick(),
      throwsA(isA<PlatformException>()),
    );
  });
}
