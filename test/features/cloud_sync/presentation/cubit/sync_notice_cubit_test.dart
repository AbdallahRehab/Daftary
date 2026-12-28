import 'package:bloc_test/bloc_test.dart';
import 'package:daftary/core/error/failure.dart';
import 'package:daftary/features/cloud_sync/domain/usecases/set_sync_enabled.dart';
import 'package:daftary/features/cloud_sync/domain/usecases/watch_sync_status.dart';
import 'package:daftary/features/cloud_sync/presentation/cubit/sync_notice_cubit.dart';
import 'package:daftary/features/cloud_sync/presentation/cubit/sync_notice_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '_fakes.dart';

/// 021 T079: SyncNoticeCubit.
void main() {
  late MockCloudSyncRepository repository;

  setUp(() {
    repository = MockCloudSyncRepository();
    when(
      () => repository.setEnabled(any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  SyncNoticeCubit build() => SyncNoticeCubit(
    WatchSyncStatus(repository),
    SetSyncEnabled(repository),
  );

  void statusIs({required bool available, required bool noticeShown}) =>
      when(() => repository.watchStatus()).thenAnswer(
        (_) => Stream.value(
          syncStatus(available: available, noticeShown: noticeShown),
        ),
      );

  blocTest<SyncNoticeCubit, SyncNoticeState>(
    'shows when available and never shown, then hides once answered',
    build: () {
      statusIs(available: true, noticeShown: false);
      return build();
    },
    act: (cubit) async {
      await cubit.check();
      expect(await cubit.answer(enableBackup: true), isTrue);
      expect(await cubit.answer(enableBackup: false), isFalse);
    },
    expect: () => const [
      SyncNoticeState(visibility: SyncNoticeVisibility.show),
      SyncNoticeState(
        visibility: SyncNoticeVisibility.hidden,
        isSaving: true,
      ),
      SyncNoticeState(visibility: SyncNoticeVisibility.hidden),
    ],
    verify: (_) {
      verify(() => repository.setEnabled(true)).called(1);
      verifyNever(() => repository.setEnabled(false));
    },
  );

  blocTest<SyncNoticeCubit, SyncNoticeState>(
    'hidden when already shown',
    build: () {
      statusIs(available: true, noticeShown: true);
      return build();
    },
    act: (cubit) => cubit.check(),
    expect: () => const [
      SyncNoticeState(visibility: SyncNoticeVisibility.hidden),
    ],
  );

  blocTest<SyncNoticeCubit, SyncNoticeState>(
    'hidden when cloud sync is not configured',
    build: () {
      statusIs(available: false, noticeShown: false);
      return build();
    },
    act: (cubit) => cubit.check(),
    expect: () => const [
      SyncNoticeState(visibility: SyncNoticeVisibility.hidden),
    ],
    verify: (_) => verifyNever(() => repository.setEnabled(any())),
  );

  blocTest<SyncNoticeCubit, SyncNoticeState>(
    'hidden when the status cannot be read',
    build: () {
      when(
        () => repository.watchStatus(),
      ).thenAnswer((_) => Stream.error(StateError('x')));
      return build();
    },
    act: (cubit) => cubit.check(),
    expect: () => const [
      SyncNoticeState(visibility: SyncNoticeVisibility.hidden),
    ],
  );

  test('an answer that cannot be saved reports false', () async {
    statusIs(available: true, noticeShown: false);
    when(
      () => repository.setEnabled(any()),
    ).thenAnswer((_) async => const Left(CacheFailure('db')));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.check();
    expect(await cubit.answer(enableBackup: true), isFalse);
  });
}
