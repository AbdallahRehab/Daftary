import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/repositories/backup_repository.dart';
import '../../domain/services/share_service.dart';

enum BackupStatus { idle, creating, restoring, created, restored, failure }

class BackupState extends Equatable {
  const BackupState({
    this.status = BackupStatus.idle,
    this.restoredRecords = 0,
    this.failure,
  });

  final BackupStatus status;
  final int restoredRecords;
  final Failure? failure;

  bool get isBusy =>
      status == BackupStatus.creating || status == BackupStatus.restoring;

  @override
  List<Object?> get props => [status, restoredRecords, failure];
}

/// Creates, shares and restores the backup file (024).
@injectable
class BackupCubit extends Cubit<BackupState> {
  BackupCubit(this._repository, this._share) : super(const BackupState());

  final BackupRepository _repository;
  final ShareService _share;

  /// Creates the file and opens the share sheet for the user to keep it
  /// somewhere other than this phone.
  Future<void> create(String password) async {
    if (state.isBusy) return;
    emit(const BackupState(status: BackupStatus.creating));
    final file = await _repository.create(password);
    final shared = await file.fold(
      (failure) async => failure,
      (path) async =>
          (await _share.shareFile(filePath: path)).getLeft().toNullable(),
    );
    if (isClosed) return;
    emit(
      shared == null
          ? const BackupState(status: BackupStatus.created)
          : BackupState(status: BackupStatus.failure, failure: shared),
    );
  }

  /// The picked file's path, or `null`.
  Future<String?> pickFile() async {
    final result = await _repository.pickFile();
    return result.fold((failure) {
      if (!isClosed) {
        emit(BackupState(status: BackupStatus.failure, failure: failure));
      }
      return null;
    }, (path) => path);
  }

  Future<void> restore(String path, String password) async {
    if (state.isBusy) return;
    emit(const BackupState(status: BackupStatus.restoring));
    final result = await _repository.restore(path, password);
    if (isClosed) return;
    emit(
      result.fold(
        (failure) =>
            BackupState(status: BackupStatus.failure, failure: failure),
        (records) => BackupState(
          status: BackupStatus.restored,
          restoredRecords: records,
        ),
      ),
    );
  }
}
