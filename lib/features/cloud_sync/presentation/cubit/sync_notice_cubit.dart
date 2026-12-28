import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/set_sync_enabled.dart';
import '../../domain/usecases/watch_sync_status.dart';
import 'sync_notice_state.dart';

/// 021 US6: the one-time question that offers cloud backup. It is due only
/// when cloud sync is available in this build and was never answered; until
/// then nothing is uploaded.
@injectable
class SyncNoticeCubit extends Cubit<SyncNoticeState> {
  SyncNoticeCubit(this._watchStatus, this._setEnabled)
    : super(const SyncNoticeState());

  final WatchSyncStatus _watchStatus;
  final SetSyncEnabled _setEnabled;

  /// Reads the status once and decides.
  Future<void> check() async {
    if (state.visibility != SyncNoticeVisibility.unknown) return;
    try {
      final status = await _watchStatus().first;
      if (isClosed) return;
      emit(
        state.copyWith(
          visibility: status.available && !status.noticeShown
              ? SyncNoticeVisibility.show
              : SyncNoticeVisibility.hidden,
        ),
      );
    } catch (_) {
      // Unknown status: never nag.
      if (!isClosed) {
        emit(state.copyWith(visibility: SyncNoticeVisibility.hidden));
      }
    }
  }

  /// Stores the user's answer. Closing the sheet without choosing counts as
  /// `false`: silence is never consent. Only the first call counts. Returns
  /// whether the answer was saved; if not, the question is asked again on
  /// the next launch and sync stays off meanwhile.
  Future<bool> answer({required bool enableBackup}) async {
    if (state.visibility != SyncNoticeVisibility.show) return false;
    emit(
      state.copyWith(
        visibility: SyncNoticeVisibility.hidden,
        isSaving: true,
      ),
    );
    final result = await _setEnabled(enableBackup);
    if (!isClosed) emit(state.copyWith(isSaving: false));
    return result.isRight();
  }
}
