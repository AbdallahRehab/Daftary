import 'package:equatable/equatable.dart';

/// [unknown] until the status is read; [show] once when the question is due;
/// [hidden] when it is not, or after it was answered.
enum SyncNoticeVisibility { unknown, show, hidden }

/// Immutable state for `SyncNoticeCubit` (constitution Principle IV).
class SyncNoticeState extends Equatable {
  const SyncNoticeState({
    this.visibility = SyncNoticeVisibility.unknown,
    this.isSaving = false,
  });

  final SyncNoticeVisibility visibility;
  final bool isSaving;

  SyncNoticeState copyWith({
    SyncNoticeVisibility? visibility,
    bool? isSaving,
  }) {
    return SyncNoticeState(
      visibility: visibility ?? this.visibility,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => [visibility, isSaving];
}
