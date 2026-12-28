import '../../../../core/error/failure.dart';

/// The file is not a backup this app can read (024).
class BackupUnreadableFailure extends Failure {
  const BackupUnreadableFailure() : super('Not a readable backup file');
}

/// The password does not open the backup, or the file is damaged (024).
class BackupPasswordFailure extends Failure {
  const BackupPasswordFailure() : super('Wrong password or damaged file');
}
