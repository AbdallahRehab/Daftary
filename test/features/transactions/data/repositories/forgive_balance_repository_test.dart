import 'package:daftary/core/database/app_database.dart'
    hide MoneyTransaction, isNull;
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_daos.dart';

/// 024: letting go of what is left settles the balance and says so.
void main() {
  late AppDatabase db;
  late TransactionsRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TransactionsRepositoryImpl(testTransactionsDao(db), db);
    await testPeopleDao(
      db,
    ).insertPerson(id: 'p1', name: 'Ahmed', createdAt: DateTime(2026));
  });
  tearDown(() => db.close());

  Future<void> add(
    String key,
    Money amount, {
    TransactionDirection direction = TransactionDirection.given,
  }) => repository.addTransaction(
    idempotencyKey: key,
    personId: 'p1',
    amount: amount,
    direction: direction,
    date: DateTime(2026, 10, 1),
  );

  Future<List<MoneyTransaction>> history() async =>
      (await repository.getPersonHistory(
        'p1',
      )).getOrElse((f) => throw StateError(f.message));

  test('settles every currency once, marked as forgiven', () async {
    await add('a', const Money.egp(100000));
    await add('b', Money.fromMinorUnits(2000, Currency.usd));
    await add(
      'c',
      const Money.egp(30000),
      direction: TransactionDirection.received,
    );

    expect((await repository.forgiveBalance('p1')).isRight(), isTrue);
    // A second tap finds nothing left.
    expect((await repository.forgiveBalance('p1')).isRight(), isTrue);

    final forgiven = (await history()).where((t) => t.isForgiven).toList();
    expect(forgiven.map((t) => t.amount).toSet(), {
      const Money.egp(70000),
      Money.fromMinorUnits(2000, Currency.usd),
    });
    for (final t in forgiven) {
      expect(t.kind, TransactionKind.repayment);
      expect(t.direction, TransactionDirection.received);
    }
    expect(
      (await testTransactionsDao(
        db,
      ).netBalanceMinorUnitsByCurrency('p1')).values,
      everyElement(0),
    );
  });

  test('works when the user is the one who owes', () async {
    await add(
      'a',
      const Money.egp(5000),
      direction: TransactionDirection.received,
    );
    await repository.forgiveBalance('p1');
    expect(
      (await history()).singleWhere((t) => t.isForgiven).direction,
      TransactionDirection.given,
    );
  });
}
