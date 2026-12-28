import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/recurring_entry.dart';
import '../../domain/repositories/recurring_entries_repository.dart';
import '../../domain/usecases/record_recurring_entry.dart';

class RecurringEntriesState extends Equatable {
  const RecurringEntriesState({
    this.entries,
    this.busy = false,
    this.failure,
  });

  /// Soonest first; `null` until loaded.
  final List<RecurringEntry>? entries;

  /// A change is being saved; the buttons wait for it.
  final bool busy;

  /// The last change that could not be saved.
  final Failure? failure;

  @override
  List<Object?> get props => [entries, busy, failure];
}

/// The recurring entries screen (024): record, skip or stop each one.
@injectable
class RecurringEntriesCubit extends Cubit<RecurringEntriesState> {
  RecurringEntriesCubit(this._repository, this._record)
    : super(const RecurringEntriesState());

  final RecurringEntriesRepository _repository;
  final RecordRecurringEntry _record;
  StreamSubscription<List<RecurringEntry>>? _subscription;

  void subscribe() {
    _subscription ??= _repository.watchAll().listen(
      (entries) =>
          emit(RecurringEntriesState(entries: entries, busy: state.busy)),
    );
  }

  Future<void> record(RecurringEntry entry) => _run(() => _record(entry));

  Future<void> skip(RecurringEntry entry) =>
      _run(() => _repository.advance(entry));

  Future<void> stop(RecurringEntry entry) =>
      _run(() => _repository.stop(entry.id));

  Future<void> _run(Future<Either<Failure, Unit>> Function() change) async {
    if (state.busy) return;
    emit(RecurringEntriesState(entries: state.entries, busy: true));
    final result = await change();
    if (isClosed) return;
    emit(
      RecurringEntriesState(
        entries: state.entries,
        failure: result.getLeft().toNullable(),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
