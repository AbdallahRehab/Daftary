import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/finance_entry.dart';
import '../entities/recurring_entry.dart';

/// The recurring entries kept on this device (024). They never sync, so two
/// phones never both ask for the same rent.
abstract class RecurringEntriesRepository {
  /// Every recurring entry, soonest first; re-emits after each change.
  Stream<List<RecurringEntry>> watchAll();

  /// Repeats [entry], which is already recorded, from its next occurrence.
  Future<Either<Failure, Unit>> repeat(FinanceEntry entry, EntryRepeat repeats);

  /// Moves [entry] past its current occurrence. Does nothing if that
  /// occurrence was already dealt with.
  Future<Either<Failure, Unit>> advance(RecurringEntry entry);

  /// Stops repeating. What was already recorded stays.
  Future<Either<Failure, Unit>> stop(String id);
}
