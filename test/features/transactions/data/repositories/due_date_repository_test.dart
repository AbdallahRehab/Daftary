import 'package:daftary/core/database/app_database.dart'
    hide MoneyTransaction, isNull;
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/domain/entities/upcoming_repayment.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_daos.dart';

/// 024: the due date is saved, edited, cleared and listed.
void main() {
  late AppDatabase db;
  late TransactionsRepositoryImpl repository;
  final due = DateTime(2026, 11, 5);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TransactionsRepositoryImpl(testTransactionsDao(db), db);
    await testPeopleDao(
      db,
    ).insertPerson(id: 'p1', name: 'Ahmed', createdAt: DateTime(2026));
  });
  tearDown(() => db.close());

  Future<MoneyTransaction> lend({DateTime? dueDate}) async =>
      (await repository.addTransaction(
        idempotencyKey: 'k',
        personId: 'p1',
        amount: const Money.egp(100000),
        direction: TransactionDirection.given,
        date: DateTime(2026, 10, 1),
        dueDate: dueDate,
      )).getOrElse((f) => throw StateError(f.message));

  Future<List<UpcomingRepayment>> upcoming() async =>
      (await repository.getUpcomingRepayments()).getOrElse(
        (f) => throw StateError(f.message),
      );

  test('a due date is stored as a day and listed until it is paid', () async {
    final loan = await lend(dueDate: DateTime(2026, 11, 5, 14, 30));
    expect(loan.dueDate, due);
    expect((await upcoming()).single.personName, 'Ahmed');

    await repository.recordRepayment(
      idempotencyKey: 'r',
      personId: 'p1',
      amount: const Money.egp(100000),
      date: DateTime(2026, 10, 20),
    );
    expect(await upcoming(), isEmpty);
  });

  test(
    'editing sets or clears it, and the history keeps the old one',
    () async {
      final loan = await lend(dueDate: due);
      Future<MoneyTransaction> edit(DateTime? dueDate) async =>
          (await repository.editTransaction(
            transactionId: loan.id,
            amount: loan.amount,
            direction: loan.direction,
            date: loan.date,
            dueDate: dueDate,
          )).getOrElse((f) => throw StateError(f.message));

      final later = DateTime(2026, 12, 1);
      expect((await edit(later)).dueDate, later);
      expect((await edit(null)).dueDate, isNull);
      expect(await upcoming(), isEmpty);

      final audits = await db.select(db.transactionAuditEntries).get();
      expect(
        audits.map((a) => a.previousValuesJson).nonNulls,
        containsAll([
          contains('"dueDate":${due.millisecondsSinceEpoch}'),
          contains('"dueDate":${later.millisecondsSinceEpoch}'),
        ]),
      );
    },
  );

  test('an archived person or a deleted loan is not listed', () async {
    final loan = await lend(dueDate: due);
    await db.customStatement('UPDATE people SET is_archived = 1');
    expect(await upcoming(), isEmpty);

    await db.customStatement('UPDATE people SET is_archived = 0');
    expect(await upcoming(), hasLength(1));
    await repository.deleteTransaction(loan.id);
    expect(await upcoming(), isEmpty);
  });
}
