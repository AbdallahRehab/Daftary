import 'package:daftary/core/database/app_database.dart'
    hide MoneyTransaction;
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:daftary/features/transactions/domain/services/split_evenly.dart';
import 'package:daftary/features/transactions/domain/usecases/split_bill.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_daos.dart';

void main() {
  test('the shares always add up to the bill', () {
    expect(splitEvenly(const Money.egp(10000), 3), const [
      Money.egp(3334),
      Money.egp(3333),
      Money.egp(3333),
    ]);
    for (final (total, parts) in [(1, 3), (99999, 7), (500, 5)]) {
      final shares = splitEvenly(Money.egp(total), parts);
      expect(shares, hasLength(parts));
      expect(shares.fold(0, (sum, s) => sum + s.minorUnits), total);
    }
    expect(() => splitEvenly(const Money.egp(1), 0), throwsArgumentError);
  });

  test('records each share once, and a retry adds only what is '
      'missing', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final people = testPeopleDao(db);
    for (final id in ['p1', 'p2']) {
      await people.insertPerson(id: id, name: id, createdAt: DateTime(2026));
    }
    final split = SplitBill(
      TransactionsRepositoryImpl(testTransactionsDao(db), db),
    );
    Future<bool> save(Map<String, Money> shares) async => (await split(
      billId: 'b',
      shares: shares,
      date: DateTime(2026, 10, 1),
      note: 'dinner',
    )).isRight();

    expect(await save({'p1': const Money.egp(3333)}), isTrue);
    const all = {'p1': Money.egp(3333), 'p2': Money.egp(3333)};
    expect(await save(all), isTrue);
    expect(await save(all), isTrue);

    final rows = await db.select(db.moneyTransactions).get();
    expect(rows.map((r) => r.personId).toSet(), {'p1', 'p2'});
    expect(rows, hasLength(2));
    for (final row in rows) {
      expect(row.direction, 'given');
      expect(row.amountMinorUnits, 3333);
      expect(row.note, 'dinner');
    }
  });
}
