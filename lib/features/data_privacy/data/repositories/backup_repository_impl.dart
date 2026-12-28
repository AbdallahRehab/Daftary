import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/data_backup.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/security/app_lifecycle_observer.dart';
import '../../../../core/security/passphrase_box.dart';
import '../../../cloud_sync/domain/usecases/set_sync_enabled.dart';
import '../../domain/entities/backup_failures.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/services/export_directory_provider.dart';

/// [BackupRepository]: the rows as JSON, gzipped, in a [PassphraseBox]. The
/// only importer of `file_selector`.
@LazySingleton(as: BackupRepository)
class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl(
    this._db,
    this._directory,
    this._lifecycle,
    this._setSyncEnabled, {
    @ignoreParam int iterations = PassphraseBox.defaultIterations,
  }) : _iterations = iterations;

  final AppDatabase _db;
  final ExportDirectoryProvider _directory;
  final AppLifecycleObserver _lifecycle;
  final SetSyncEnabled _setSyncEnabled;
  final int _iterations;

  /// Far above any real backup; a larger file is not one.
  static const int _maxBytes = 100 * 1024 * 1024;

  @override
  Future<Either<Failure, String>> create(String password) async {
    try {
      final content = await _db.readBackup();
      final sealed = await compute(_seal, (content, password, _iterations));
      final directory = await _directory.resolve();
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final file = File(
        p.join(
          directory.path,
          'daftary-backup-${now.year}${two(now.month)}${two(now.day)}.daftary',
        ),
      );
      await file.writeAsBytes(sealed, flush: true);
      return Right(file.path);
    } catch (e) {
      return Left(CacheFailure('Failed to create the backup: $e'));
    }
  }

  @override
  Future<Either<Failure, String?>> pickFile() async {
    try {
      // No type filter: phones do not know the file type, and would grey
      // the backup out. What was picked is checked when it is opened.
      final file = await _lifecycle.runExternalActivity(openFile);
      return Right(file?.path);
    } catch (e) {
      return Left(CacheFailure('Failed to open the file list: $e'));
    }
  }

  @override
  Future<Either<Failure, int>> restore(String path, String password) async {
    try {
      final file = File(path);
      if (await file.length() > _maxBytes) {
        return const Left(BackupUnreadableFailure());
      }
      final backup = await compute(_open, (await file.readAsBytes(), password));
      // Before the records change, so nothing is uploaded half way.
      final paused = await _setSyncEnabled(false);
      return await paused.fold(
        (failure) async => Left(failure),
        (_) async => Right(await _db.restoreBackup(backup)),
      );
    } on PassphraseBoxException catch (e) {
      return Left(switch (e.error) {
        PassphraseBoxError.notABox => const BackupUnreadableFailure(),
        PassphraseBoxError.wrongPassphrase => const BackupPasswordFailure(),
      });
    } on FormatException {
      return const Left(BackupUnreadableFailure());
    } catch (e) {
      return Left(CacheFailure('Failed to restore the backup: $e'));
    }
  }
}

Uint8List _seal((Map<String, Object?>, String, int) input) {
  final (content, password, iterations) = input;
  return PassphraseBox.seal(
    Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(content)))),
    password,
    iterations: iterations,
  );
}

Map<String, Object?> _open((Uint8List, String) input) {
  final (bytes, password) = input;
  final decoded = jsonDecode(
    utf8.decode(gzip.decode(PassphraseBox.open(bytes, password))),
  );
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Unknown backup format');
  }
  return decoded;
}
