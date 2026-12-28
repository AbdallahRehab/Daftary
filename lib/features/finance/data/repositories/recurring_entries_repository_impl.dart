import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/watch_tables.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/finance_entry.dart';
import '../../domain/entities/finance_entry_type.dart';
import '../../domain/entities/recurring_entry.dart';
import '../../domain/repositories/recurring_entries_repository.dart';
import '../models/finance_entry_mapper.dart';

@LazySingleton(as: RecurringEntriesRepository)
class RecurringEntriesRepositoryImpl implements RecurringEntriesRepository {
  RecurringEntriesRepositoryImpl(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<RecurringEntry>> watchAll() => _db
      .changesOf({_db.recurringEntries, _db.financeCategories})
      .asyncMap((_) => _all());

  Future<List<RecurringEntry>> _all() async {
    final query = _db.select(_db.recurringEntries).join([
      db.leftOuterJoin(
        _db.financeCategories,
        _db.financeCategories.id.equalsExp(_db.recurringEntries.categoryId),
      ),
    ])..orderBy([db.OrderingTerm(expression: _db.recurringEntries.nextDate)]);
    return [
      for (final joined in await query.get())
        _toDomain(
          joined.readTable(_db.recurringEntries),
          joined.readTableOrNull(_db.financeCategories),
        ),
    ];
  }

  RecurringEntry _toDomain(
    db.RecurringEntryRow row,
    db.FinanceCategory? category,
  ) => RecurringEntry(
    id: row.id,
    type: financeEntryTypeFromDb(row.type),
    categoryId: row.categoryId,
    categoryName: category?.name,
    categoryIcon: category?.icon,
    amount: Money.fromMinorUnits(
      row.amountMinorUnits,
      Currency.fromCode(row.currencyCode),
    ),
    note: row.note,
    repeats: EntryRepeat.values.byName(row.repeats),
    anchorDay: row.anchorDay,
    nextDate: DateTime.fromMillisecondsSinceEpoch(row.nextDate),
  );

  @override
  Future<Either<Failure, Unit>> repeat(
    FinanceEntry entry,
    EntryRepeat repeats,
  ) => _write(() {
    final next = nextOccurrence(entry.date, repeats, entry.date.day);
    return _db
        .into(_db.recurringEntries)
        .insert(
          db.RecurringEntriesCompanion.insert(
            id: const Uuid().v4(),
            type: entry.type.dbValue,
            categoryId: entry.categoryId,
            amountMinorUnits: entry.amount.minorUnits,
            currencyCode: entry.amount.currency.code,
            note: db.Value(entry.note),
            repeats: repeats.name,
            anchorDay: entry.date.day,
            nextDate: dateOnlyMillis(next),
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  });

  @override
  Future<Either<Failure, Unit>> advance(RecurringEntry entry) => _write(
    () =>
        (_db.update(_db.recurringEntries)..where(
              (t) =>
                  t.id.equals(entry.id) &
                  t.nextDate.equals(dateOnlyMillis(entry.nextDate)),
            ))
            .write(
              db.RecurringEntriesCompanion(
                nextDate: db.Value(dateOnlyMillis(entry.following)),
              ),
            ),
  );

  @override
  Future<Either<Failure, Unit>> stop(String id) => _write(
    () => (_db.delete(
      _db.recurringEntries,
    )..where((t) => t.id.equals(id))).go(),
  );

  Future<Either<Failure, Unit>> _write(Future<Object?> Function() body) async {
    try {
      await body();
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to save the recurring entry: $e'));
    }
  }
}
