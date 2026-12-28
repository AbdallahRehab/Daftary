import 'dart:io';

import 'package:daftary/core/database/app_database.dart';
import 'package:daftary/core/error/failure.dart';
import 'package:daftary/core/security/app_lifecycle_observer.dart';
import 'package:daftary/features/cloud_sync/domain/usecases/set_sync_enabled.dart';
import 'package:daftary/features/data_privacy/data/repositories/backup_repository_impl.dart';
import 'package:daftary/features/data_privacy/domain/entities/backup_failures.dart';
import 'package:daftary/features/data_privacy/domain/services/export_directory_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _SetSyncEnabled extends Mock implements SetSyncEnabled {}

class _Lifecycle extends Fake implements AppLifecycleObserver {}

class _Directory implements ExportDirectoryProvider {
  _Directory(this.directory);

  final Directory directory;

  @override
  Future<Directory> resolve() async => directory;
}

void main() {
  late AppDatabase db;
  late Directory directory;
  late _SetSyncEnabled setSyncEnabled;
  late BackupRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    directory = await Directory.systemTemp.createTemp('backup_test');
    setSyncEnabled = _SetSyncEnabled();
    when(
      () => setSyncEnabled(false),
    ).thenAnswer((_) async => const Right(unit));
    repository = BackupRepositoryImpl(
      db,
      _Directory(directory),
      _Lifecycle(),
      setSyncEnabled,
      iterations: 10,
    );
    await db
        .into(db.people)
        .insert(
          PeopleCompanion.insert(
            id: 'p1',
            name: 'Mona',
            normalizedName: 'mona',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
  });
  tearDown(() async {
    await db.close();
    await directory.delete(recursive: true);
  });

  Future<String> create() async =>
      (await repository.create('password1')).getOrElse(
        (f) => throw StateError(f.message),
      );

  Future<int> people() async => (await db.select(db.people).get()).length;

  test('a backup restores after the records are gone, with sync switched '
      'off first', () async {
    final path = await create();
    await db.delete(db.people).go();

    final result = await repository.restore(path, 'password1');
    expect(result.toNullable(), 1);
    expect(await people(), 1);
    verify(() => setSyncEnabled(false)).called(1);
  });

  test('a wrong password or another file changes nothing, not even '
      'sync', () async {
    final path = await create();
    final other = File('${directory.path}/photo.jpg')
      ..writeAsBytesSync(List.filled(500, 7));
    await db.delete(db.people).go();

    expect(
      (await repository.restore(path, 'password2')).getLeft().toNullable(),
      isA<BackupPasswordFailure>(),
    );
    expect(
      (await repository.restore(other.path, 'password1'))
          .getLeft()
          .toNullable(),
      isA<BackupUnreadableFailure>(),
    );
    expect(await people(), 0);
    verifyNever(() => setSyncEnabled(any()));
  });

  test('stops when sync cannot be switched off', () async {
    final path = await create();
    await db.delete(db.people).go();
    when(
      () => setSyncEnabled(false),
    ).thenAnswer((_) async => const Left(CacheFailure('x')));
    expect((await repository.restore(path, 'password1')).isLeft(), isTrue);
    expect(await people(), 0);
  });
}
