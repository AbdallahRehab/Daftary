import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';

/// The password-protected backup file (024). Works with no account and no
/// internet.
abstract class BackupRepository {
  /// Writes a backup sealed with [password] and returns its path.
  Future<Either<Failure, String>> create(String password);

  /// Lets the user pick a file; `null` when they pick none.
  Future<Either<Failure, String?>> pickFile();

  /// Replaces the records on this phone with the backup at [path], and
  /// switches cloud sync off. Returns how many people, transactions and
  /// entries came back. On any failure the records stay as they were.
  Future<Either<Failure, int>> restore(String path, String password);
}
