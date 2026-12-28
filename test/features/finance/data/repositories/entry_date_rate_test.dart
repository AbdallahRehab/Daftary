import 'package:daftary/core/database/app_database.dart' hide isNull;
import 'package:daftary/core/date/app_clock.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/currency/data/repositories/currency_repository_impl.dart';
import 'package:daftary/features/finance/data/repositories/finance_repository_impl.dart';
import 'package:daftary/features/finance/domain/entities/finance_entry_type.dart';
import 'package:daftary/features/finance/domain/entities/finance_history_filter.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/stream_recorder.dart';
import '../../../../helpers/test_daos.dart';

/// 024 (022 Q2 = B): an entry in a foreign currency counts at the rate in
/// force when it was recorded.
void main() {
  late AppDatabase db;
  late FinanceRepositoryImpl finance;
  late CurrencyRepositoryImpl currency;
  const groceries = 'seed_groceries';
  final january = DateRange(
    start: DateTime(2026, 1, 1),
    end: DateTime(2026, 1, 31),
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    finance = FinanceRepositoryImpl(testFinanceDao(db));
    currency = CurrencyRepositoryImpl(
      testCurrencyDao(db),
      const SystemAppClock(),
    );
    await db.select(db.financeCategories).get();
  });
  tearDown(() => db.close());

  Future<void> rate(double value, {String from = 'USD'}) async => rightOf(
    await currency.setExchangeRate(
      currencyCode: from,
      relativeToCurrencyCode: 'EGP',
      rate: value,
    ),
  );

  Future<String> spend(int minorUnits, String key, Currency currency) async =>
      rightOf(
        await finance.addEntry(
          idempotencyKey: key,
          categoryId: groceries,
          type: FinanceEntryType.expense,
          amount: Money.fromMinorUnits(minorUnits, currency),
          date: DateTime(2026, 1, 15),
        ),
      ).id;

  Future<List<Money>> expense() async =>
      rightOf(await finance.getSummaryTotals(january)).expense;

  test('a new rate does not change what was already recorded', () async {
    await rate(50);
    await spend(1000, 'a', Currency.usd);
    await rate(60);
    await spend(1000, 'b', Currency.usd);
    await spend(700, 'c', Currency.egp);

    // 500.00 + 600.00 + 7.00, as one total.
    expect(await expense(), [const Money.egp(110700)]);
    expect(
      rightOf(await finance.getCategoryTotals(january)).single.totals,
      [const Money.egp(110700)],
    );
  });

  test('an entry recorded with no rate keeps its own currency, to be '
      "converted at today's rate", () async {
    await spend(1000, 'a', Currency.usd);
    await rate(50);
    expect(await expense(), [Money.fromMinorUnits(1000, Currency.usd)]);
  });

  test('editing the amount keeps the rate; changing the currency takes the '
      'new one', () async {
    await rate(50);
    await rate(13, from: 'SAR');
    final id = await spend(1000, 'a', Currency.usd);
    await rate(60);

    Future<void> edit(Money amount) async => rightOf(
      await finance.editEntry(
        entryId: id,
        categoryId: groceries,
        amount: amount,
        date: DateTime(2026, 1, 15),
      ),
    );

    await edit(Money.fromMinorUnits(2000, Currency.usd));
    expect(await expense(), [const Money.egp(100000)]);

    await edit(Money.fromMinorUnits(2000, Currency.sar));
    expect(await expense(), [const Money.egp(26000)]);

    await edit(const Money.egp(500));
    expect(await expense(), [const Money.egp(500)]);
    expect((await db.select(db.financeEntries).getSingle()).rateMicros, isNull);
  });

  test('a rate to another primary currency is not used', () async {
    await rate(50);
    await spend(1000, 'a', Currency.usd);
    rightOf(await currency.setPrimaryCurrency('USD'));
    expect(await expense(), [Money.fromMinorUnits(1000, Currency.usd)]);
  });
}
