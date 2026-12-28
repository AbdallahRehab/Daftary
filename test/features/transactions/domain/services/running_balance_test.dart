import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/domain/services/running_balance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026);
  MoneyTransaction row(
    Money amount,
    TransactionDirection direction, {
    TransactionKind kind = TransactionKind.initialExchange,
    bool counts = true,
  }) => MoneyTransaction(
    id: 't',
    idempotencyKey: 'k',
    personId: 'p1',
    amount: amount,
    direction: direction,
    kind: kind,
    date: now,
    createdAt: now,
    countsTowardBalance: counts,
  );
  const given = TransactionDirection.given;
  const received = TransactionDirection.received;

  test('adds up from the oldest row, through zero and into the other '
      'direction', () {
    expect(
      runningBalances([
        row(const Money.egp(150000), given),
        row(const Money.egp(100000), given),
        row(
          const Money.egp(250000),
          received,
          kind: TransactionKind.repayment,
        ),
        row(const Money.egp(5000), received),
      ]),
      const [
        Money.egp(150000),
        Money.egp(250000),
        Money.egp(0),
        Money.egp(-5000),
      ],
    );
  });

  test('keeps each currency apart', () {
    const usd = Money.fromMinorUnits(1000, Currency.usd);
    expect(
      runningBalances([
        row(const Money.egp(100), given),
        row(usd, received),
        row(const Money.egp(50), given),
      ]),
      [const Money.egp(100), usd.negate(), const Money.egp(150)],
    );
  });

  test('a contribution has no balance and changes none', () {
    expect(
      runningBalances([
        row(const Money.egp(100), given),
        row(
          const Money.egp(900),
          given,
          kind: TransactionKind.occasionContribution,
        ),
        row(const Money.egp(50), given),
      ]),
      const [Money.egp(100), null, Money.egp(150)],
    );
  });

  test('empty history', () => expect(runningBalances(const []), isEmpty));

  test('socialNets adds up occasion money per currency, without loans or '
      'money not expected back', () {
    MoneyTransaction gift(
      Money amount,
      TransactionDirection direction, {
      bool counts = true,
    }) => row(
      amount,
      direction,
      kind: TransactionKind.occasionContribution,
      counts: counts,
    );
    const usd = Money.fromMinorUnits(1000, Currency.usd);
    expect(
      socialNets([
        row(const Money.egp(90000), given),
        gift(const Money.egp(50000), received),
        gift(const Money.egp(20000), given),
        gift(usd, given),
        gift(const Money.egp(70000), given, counts: false),
      ]),
      const [Money.egp(-30000), usd],
    );
    expect(socialNets([row(const Money.egp(1), given)]), isEmpty);
  });
}
