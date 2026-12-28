import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/domain/services/upcoming_repayments.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const given = TransactionDirection.given;
  const received = TransactionDirection.received;

  MoneyTransaction row(
    String id,
    int minor,
    TransactionDirection direction, {
    int? dueDay,
    int day = 1,
    TransactionKind kind = TransactionKind.initialExchange,
    Currency currency = Currency.egp,
  }) => MoneyTransaction(
    id: id,
    idempotencyKey: id,
    personId: 'p1',
    amount: Money.fromMinorUnits(minor, currency),
    direction: direction,
    kind: kind,
    date: DateTime(2026, 10, day),
    createdAt: DateTime(2026, 10, day),
    dueDate: dueDay == null ? null : DateTime(2026, 11, dueDay),
  );

  /// `id: remaining` of each result, in order.
  Map<String, int> due(List<MoneyTransaction> history) => {
    for (final r in upcomingRepaymentsOf(
      personId: 'p1',
      personName: 'Ahmed',
      history: history,
    ))
      r.transactionId: r.remaining.minorUnits,
  };

  test('an unpaid loan is due in full, whichever way it goes', () {
    expect(due([row('a', 1000, given, dueDay: 5)]), {'a': 1000});
    expect(due([row('a', 1000, received, dueDay: 5)]), {'a': 1000});
  });

  test('a repayment settles the loan due first', () {
    final history = [
      row('late', 1000, given, dueDay: 20),
      row('soon', 1000, given, dueDay: 5),
      row('pay', 1300, received, kind: TransactionKind.repayment),
    ];
    expect(due(history), {'late': 700});
  });

  test('a loan with no due date is settled last', () {
    final history = [
      row('open', 1000, given),
      row('soon', 1000, given, dueDay: 5),
      row('pay', 400, received, kind: TransactionKind.repayment),
    ];
    expect(due(history), {'soon': 600});
  });

  test('nothing is due once settled, or when the balance has turned', () {
    final loan = row('a', 1000, given, dueDay: 5);
    expect(
      due([loan, row('p', 1000, received, kind: TransactionKind.repayment)]),
      isEmpty,
    );
    expect(due([loan, row('b', 5000, received)]), isEmpty);
  });

  test('money borrowed back counts against the loan', () {
    expect(
      due([row('a', 1000, given, dueDay: 5), row('b', 300, received)]),
      {'a': 700},
    );
  });

  test('currencies are kept apart and occasion money is ignored', () {
    final history = [
      row('egp', 1000, given, dueDay: 9),
      row('usd', 500, received, dueDay: 2, currency: Currency.usd),
      row(
        'gift',
        1000,
        received,
        kind: TransactionKind.occasionContribution,
      ),
    ];
    final result = upcomingRepaymentsOf(
      personId: 'p1',
      personName: 'Ahmed',
      history: history,
    );
    expect(result.map((r) => r.transactionId), ['usd', 'egp']);
    expect(result.first.theyPayYou, isFalse);
    expect(result.last.remaining, const Money.egp(1000));
  });

  test('overdue starts the day after the due date', () {
    final item = upcomingRepaymentsOf(
      personId: 'p1',
      personName: 'Ahmed',
      history: [row('a', 1000, given, dueDay: 5)],
    ).single;
    expect(item.isOverdueOn(DateTime(2026, 11, 5, 23)), isFalse);
    expect(item.isOverdueOn(DateTime(2026, 11, 6)), isTrue);
  });
}
