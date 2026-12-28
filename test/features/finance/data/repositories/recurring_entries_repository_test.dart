import 'package:daftary/core/database/app_database.dart'
    hide FinanceEntry, isNull;
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/finance/data/repositories/finance_repository_impl.dart';
import 'package:daftary/features/finance/data/repositories/recurring_entries_repository_impl.dart';
import 'package:daftary/features/finance/domain/entities/finance_entry.dart';
import 'package:daftary/features/finance/domain/entities/finance_entry_type.dart';
import 'package:daftary/features/finance/domain/entities/recurring_entry.dart';
import 'package:daftary/features/finance/domain/usecases/record_recurring_entry.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/stream_recorder.dart';
import '../../../../helpers/test_daos.dart';

/// 024: recurring entries wait to be recorded, once per occurrence.
void main() {
  group('nextOccurrence', () {
    test('weekly is seven days later, across a month end', () {
      expect(
        nextOccurrence(DateTime(2026, 1, 28), EntryRepeat.weekly, 28),
        DateTime(2026, 2, 4),
      );
    });

    test('monthly from the 31st clamps to short months and returns', () {
      var day = DateTime(2026, 1, 31);
      final days = <DateTime>[];
      for (var i = 0; i < 3; i++) {
        days.add(day = nextOccurrence(day, EntryRepeat.monthly, 31));
      }
      expect(days, [
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
        DateTime(2026, 4, 30),
      ]);
    });

    test('monthly crosses the year', () {
      expect(
        nextOccurrence(DateTime(2026, 12, 5), EntryRepeat.monthly, 5),
        DateTime(2027, 1, 5),
      );
    });
  });

  group('repository', () {
    late AppDatabase db;
    late FinanceRepositoryImpl finance;
    late RecurringEntriesRepositoryImpl recurring;
    late RecordRecurringEntry record;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      finance = FinanceRepositoryImpl(testFinanceDao(db));
      recurring = RecurringEntriesRepositoryImpl(db);
      record = RecordRecurringEntry(finance, recurring);
    });
    tearDown(() => db.close());

    Future<FinanceEntry> rent() async => rightOf(
      await finance.addEntry(
        idempotencyKey: 'k',
        categoryId: 'seed_rent',
        type: FinanceEntryType.expense,
        amount: const Money.egp(300000),
        date: DateTime(2026, 1, 31),
        note: 'flat',
      ),
    );

    test('repeats from the next occurrence and names its category', () async {
      rightOf(await recurring.repeat(await rent(), EntryRepeat.monthly));
      final entry = (await recurring.watchAll().first).single;
      expect(entry.nextDate, DateTime(2026, 2, 28));
      expect(entry.anchorDay, 31);
      expect(entry.categoryName, 'Rent');
      expect(entry.amount, const Money.egp(300000));
      expect(entry.note, 'flat');
    });

    test('recording twice records one entry on its own date and moves on '
        'once', () async {
      rightOf(await recurring.repeat(await rent(), EntryRepeat.monthly));
      final entry = (await recurring.watchAll().first).single;
      rightOf(await record(entry));
      rightOf(await record(entry));

      final history = rightOf(await finance.getHistory());
      expect(history.map((e) => e.date), [
        DateTime(2026, 2, 28),
        DateTime(2026, 1, 31),
      ]);
      expect(
        (await recurring.watchAll().first).single.nextDate,
        DateTime(2026, 3, 31),
      );
    });

    test(
      'skipping records nothing; stopping keeps what was recorded',
      () async {
        rightOf(await recurring.repeat(await rent(), EntryRepeat.weekly));
        final entry = (await recurring.watchAll().first).single;
        rightOf(await recurring.advance(entry));
        expect(
          (await recurring.watchAll().first).single.nextDate,
          DateTime(2026, 2, 14),
        );
        rightOf(await recurring.stop(entry.id));
        expect(await recurring.watchAll().first, isEmpty);
        expect(rightOf(await finance.getHistory()), hasLength(1));
      },
    );
  });
}
