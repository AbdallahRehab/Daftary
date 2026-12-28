import '../../../../core/money/money.dart';
import '../entities/money_transaction.dart';

/// Whether [transaction] is part of the person's balance: the Dart twin of
/// the filter in `BalanceQueries`. Occasion money never is (022 Q1).
bool countsInBalance(MoneyTransaction transaction) =>
    transaction.kind != TransactionKind.occasionContribution;

/// The occasion money between the user and a person, net per currency:
/// positive means the user gave more. Contributions marked as not expected
/// back (condolences, by default) are left out. Empty when there are none;
/// a zero net means the two are even.
List<Money> socialNets(List<MoneyTransaction> history) {
  final nets = <Currency, Money>{};
  for (final transaction in history) {
    if (countsInBalance(transaction) || !transaction.countsTowardBalance) {
      continue;
    }
    nets.update(
      transaction.amount.currency,
      (net) => net.add(_signed(transaction)),
      ifAbsent: () => _signed(transaction),
    );
  }
  return nets.values.toList();
}

/// The net after each row of [history] (oldest first), in that row's own
/// currency: `given` minus `received`, so positive means they owe you. A row
/// that does not count toward the balance gets `null`.
///
/// Currencies are never mixed, so no exchange rate is needed and the last
/// value of each currency equals that currency's net in the balance.
List<Money?> runningBalances(List<MoneyTransaction> history) {
  final nets = <Currency, Money>{};
  return [
    for (final transaction in history)
      countsInBalance(transaction)
          ? nets.update(
              transaction.amount.currency,
              (net) => net.add(_signed(transaction)),
              ifAbsent: () => _signed(transaction),
            )
          : null,
  ];
}

Money _signed(MoneyTransaction transaction) =>
    transaction.direction == TransactionDirection.given
    ? transaction.amount
    : transaction.amount.negate();
