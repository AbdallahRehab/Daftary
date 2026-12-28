import 'package:daftary/core/error/failure.dart';
import 'package:daftary/core/sync/remote/secure_local_storage.dart';
import 'package:daftary/core/sync/sync_scheduler.dart';
import 'package:daftary/features/cloud_sync/data/services/supabase_cloud_copy_eraser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../core/sync/fakes/sync_harness.dart';
import '../../../core/sync/fakes/sync_test_doubles.dart';

class _MockStorage extends Mock implements FlutterSecureStorage {}

/// Runs the action directly; no cycle is ever in flight here.
class _InlineScheduler extends Fake implements SyncScheduler {
  @override
  Future<T> runExclusive<T>(
    Future<T> Function() action, {
    bool resetBackoff = false,
  }) => action();
}

/// Never becomes reachable.
class _UnreachableSupabase extends FakeSupabaseInitializer {
  @override
  Future<bool> ensureInitialized() async {
    initializeCalls++;
    return false;
  }
}

/// What a wipe does while sync is switched off.
void main() {
  late SyncHarness h;
  late _MockStorage storage;
  late _UnreachableSupabase supabase;
  late int localWipes;

  setUp(() async {
    h = SyncHarness();
    await h.store.writeState(
      (s) => s.copyWith(enabled: false, noticeShown: true),
    );
    storage = _MockStorage();
    supabase = _UnreachableSupabase();
    localWipes = 0;
    when(
      () => storage.delete(key: any(named: 'key')),
    ).thenAnswer((_) async {});
  });
  tearDown(() => h.close());

  void hasSession(bool value) => when(
    () => storage.containsKey(key: SecureLocalStorage.sessionKey),
  ).thenAnswer((_) async => value);

  Future<Either<Failure, Unit>> wipe({required bool eraseCloudCopy}) =>
      SupabaseCloudCopyEraser(
        supabase,
        _InlineScheduler(),
        h.store,
        storage,
      ).wipe(
        eraseCloudCopy: eraseCloudCopy,
        wipeLocalData: () async {
          localWipes++;
          return const Right(unit);
        },
      );

  test('"Delete my data" tries the cloud copy, and deletes nothing when it '
      'cannot be reached', () async {
    hasSession(true);
    final result = await wipe(eraseCloudCopy: true);
    expect(supabase.initializeCalls, 1);
    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    expect(localWipes, 0);
  });

  test('the Forgot-PIN wipe makes no request and wipes the device', () async {
    hasSession(true);
    final result = await wipe(eraseCloudCopy: false);
    expect(supabase.initializeCalls, 0);
    expect(result.isRight(), isTrue);
    expect(localWipes, 1);
  });

  test('never signed in: nothing to erase, the device is wiped', () async {
    hasSession(false);
    final result = await wipe(eraseCloudCopy: true);
    expect(supabase.initializeCalls, 0);
    expect(result.isRight(), isTrue);
    expect(localWipes, 1);
  });
}
