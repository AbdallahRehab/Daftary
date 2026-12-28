import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../entities/recurring_entry.dart';
import '../repositories/finance_repository.dart';
import '../repositories/recurring_entries_repository.dart';

/// Records the current occurrence of a recurring entry on its own date, then
/// moves to the next one (024).
@injectable
class RecordRecurringEntry {
  const RecordRecurringEntry(this._finance, this._recurring);

  final FinanceRepository _finance;
  final RecurringEntriesRepository _recurring;

  Future<Either<Failure, Unit>> call(RecurringEntry entry) async {
    final day = entry.nextDate;
    final added = await _finance.addEntry(
      // One key per occurrence, so a second tap or a retry after a failed
      // advance never records it twice.
      idempotencyKey:
          'recurring:${entry.id}:${day.year}-${day.month}-${day.day}',
      categoryId: entry.categoryId,
      type: entry.type,
      amount: entry.amount,
      date: day,
      note: entry.note,
    );
    return added.fold(left, (_) => _recurring.advance(entry));
  }
}
