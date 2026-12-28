import 'package:daftary/core/di/injection.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/security/screenshot_protection_service.dart';
import 'package:daftary/core/security/screenshot_setting.dart';
import 'package:daftary/features/app_lock/data/repositories/app_lock_repository_impl.dart';
import 'package:daftary/features/app_lock/domain/entities/app_lock_config.dart';
import 'package:daftary/features/app_lock/domain/services/biometric_service.dart';
import 'package:daftary/features/app_lock/domain/services/lockout_policy.dart';
import 'package:daftary/features/app_lock/domain/services/pin_hasher.dart';
import 'package:daftary/features/app_lock/domain/usecases/disable_app_lock.dart';
import 'package:daftary/features/app_lock/domain/usecases/enable_app_lock.dart';
import 'package:daftary/features/app_lock/domain/usecases/get_app_lock_config.dart';
import 'package:daftary/features/app_lock/domain/usecases/record_failed_pin_attempt.dart';
import 'package:daftary/features/app_lock/domain/usecases/set_biometric_enabled.dart';
import 'package:daftary/features/app_lock/domain/usecases/set_inactivity_timeout.dart';
import 'package:daftary/features/app_lock/domain/usecases/verify_biometric.dart';
import 'package:daftary/features/app_lock/domain/usecases/verify_pin.dart';
import 'package:daftary/features/app_lock/presentation/cubit/app_lock_settings_cubit.dart';
import 'package:daftary/features/app_lock/presentation/pages/security_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../features/app_lock/helpers/fake_secure_app_lock_storage.dart';

class _MockBiometricService extends Mock implements BiometricService {}

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _FakeProtection extends Fake implements ScreenshotProtectionService {
  _FakeProtection(this.calls);

  final List<String> calls;

  @override
  Future<void> enable() async => calls.add('enable');

  @override
  Future<void> disable() async => calls.add('disable');
}

/// T077 — Security settings over the real cubit, use cases and repository
/// (in-memory secure storage, mocked biometrics).
void main() {
  late FakeSecureAppLockStorage storage;
  late AppLockRepositoryImpl repository;
  late _MockBiometricService biometrics;
  late _MockSecureStorage secureStorage;
  late List<String> screenshotCalls;

  setUp(() {
    storage = FakeSecureAppLockStorage();
    repository = AppLockRepositoryImpl(
      storage,
      Pbkdf2PinHasher(iterations: 5),
      const EscalatingLockoutPolicy(),
      runPinWork: runPinWorkInline,
    );
    biometrics = _MockBiometricService();
    when(() => biometrics.isAvailable()).thenAnswer((_) async => false);
    screenshotCalls = [];
    secureStorage = _MockSecureStorage();
    when(
      () => secureStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => secureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => secureStorage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async {});
    getIt.registerSingleton<ScreenshotSetting>(
      ScreenshotSetting(secureStorage, _FakeProtection(screenshotCalls)),
    );
    getIt.registerFactory<AppLockSettingsCubit>(
      () => AppLockSettingsCubit(
        GetAppLockConfig(repository),
        biometrics,
        EnableAppLock(repository),
        DisableAppLock(repository),
        SetBiometricEnabled(repository, biometrics),
        SetInactivityTimeout(repository),
        VerifyPin(repository),
        VerifyBiometric(repository, biometrics),
        RecordFailedPinAttempt(repository),
      ),
    );
  });

  tearDown(() => getIt.reset());

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SecuritySettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enableWithPin(String pin) async {
    await repository.setPin(pin);
    await repository.enableAppLock();
  }

  testWidgets('App Lock off: only its switch and the screenshots switch '
      'are shown', (tester) async {
    await pumpPage(tester);

    expect(find.text('Lock Daftary'), findsOneWidget);
    expect(find.text('Change PIN'), findsNothing);
    expect(find.text('After 1 minute'), findsNothing);
    expect(find.text('Allow screenshots'), findsOneWidget);
  });

  testWidgets('App Lock on: timeout, Change PIN, and an explained, disabled '
      'biometric toggle when biometrics are unavailable', (tester) async {
    await enableWithPin('1234');
    await pumpPage(tester);

    expect(find.text('Change PIN'), findsOneWidget);
    expect(find.textContaining('Not available on this device'), findsOneWidget);
    final biometricSwitch = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Unlock with fingerprint or face'),
    );
    expect(biometricSwitch.onChanged, isNull);

    await tester.scrollUntilVisible(find.text('Immediately'), 100);
    await tester.tap(find.text('Immediately'));
    await tester.pumpAndSettle();
    expect(storage.config?.inactivityTimeout, InactivityTimeout.immediately);
  });

  testWidgets('turning App Lock off asks for confirmation, then the current '
      'PIN, then deletes it', (tester) async {
    await enableWithPin('1234');
    await pumpPage(tester);

    await tester.tap(find.text('Lock Daftary'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock?'), findsOneWidget);
    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();

    // Biometric is not an active method, so the PIN prompt comes up.
    expect(find.text('Enter your PIN'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '9999');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text("That PIN isn't right. Try again."), findsOneWidget);
    expect(storage.config?.isEnabled, isTrue);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(storage.config?.isEnabled, isFalse);
    expect(storage.credential, isNull);
    expect(find.text('App lock is off'), findsOneWidget);
    expect(find.text('Change PIN'), findsNothing);
  });

  testWidgets('screenshots are blocked until allowed, and can be blocked '
      'again', (tester) async {
    await pumpPage(tester);
    final tile = find.widgetWithText(SwitchListTile, 'Allow screenshots');
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);
    expect(screenshotCalls, ['disable']);
    verify(
      () => secureStorage.write(
        key: ScreenshotSetting.storageKey,
        value: 'true',
      ),
    ).called(1);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(screenshotCalls, ['disable', 'enable']);
    verify(
      () => secureStorage.delete(key: ScreenshotSetting.storageKey),
    ).called(1);
  });

  testWidgets('a choice that cannot be saved switches back and says so', (
    tester,
  ) async {
    when(
      () => secureStorage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenThrow(Exception('locked'));
    await pumpPage(tester);
    final tile = find.widgetWithText(SwitchListTile, 'Allow screenshots');

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(screenshotCalls, isEmpty);
  });

  testWidgets('cancelling the confirmation keeps App Lock on', (tester) async {
    await enableWithPin('1234');
    await pumpPage(tester);

    await tester.tap(find.text('Lock Daftary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(storage.config?.isEnabled, isTrue);
    expect(find.text('Enter your PIN'), findsNothing);
  });
}
