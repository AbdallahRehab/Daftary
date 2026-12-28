import '../../../../core/money/money.dart';
import '../entities/money_transaction.dart';

/// Whether [transaction] is part of the person's balance: the Dart twin of
/// the filter in `BalanceQueries` (008 FR-018).
bool countsInBalance(MoneyTransaction transaction) =>
    transaction.kind != TransactionKind.occasionContribution ||
    transaction.countsTowardBalance;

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
