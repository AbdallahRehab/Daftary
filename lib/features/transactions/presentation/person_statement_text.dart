import '../../../core/date/app_date_formatter.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/money/egp_formatter.dart';
import '../../../core/money/money.dart';
import '../domain/entities/money_transaction.dart';
import '../domain/services/running_balance.dart';

/// The statement of account the user sends to [personName], as plain text so
/// it works in any messaging app. It is worded for the person receiving it
/// ("you" is them).
///
/// It lists only rows that count toward the balance, oldest first, and ends
/// with what is left in each currency, so the lines always add up to the
/// totals. Notes are left out: they are the user's own and may be private.
String personStatementText({
  required AppLocalizations l10n,
  required String locale,
  required String personName,
  required List<MoneyTransaction> history,
  required DateTime asOf,
}) {
  final dates = AppDateFormatter(locale: locale);
  final amounts = EgpFormatter(locale: locale);
  // Isolated so an amount or a date never reorders inside Arabic text. Its
  // own first letter sets the direction: `1,700 ج.م` reads right to left.
  String isolate(String text) => '\u2068$text\u2069';
  String money(Money amount) =>
      isolate(amounts.formatWithSymbol(amount.abs()));

  final counted = history.where(countsInBalance).toList();
  final balances = runningBalances(counted);
  final closing = <Currency, Money>{
    for (final net in balances.nonNulls) net.currency: net,
  };

  return [
    l10n.statementTitle(personName),
    l10n.statementAsOf(isolate(dates.format(asOf))),
    '',
    for (final transaction in counted)
      _line(l10n, transaction, dates, money, isolate),
    '',
    for (final net in closing.values)
      if (net.isPositive)
        l10n.statementYouOweMe(money(net))
      else if (net.isNegative)
        l10n.statementIOweYou(money(net)),
    if (closing.values.every((net) => net.isZero)) l10n.statementSettled,
  ].join('\n');
}

String _line(
  AppLocalizations l10n,
  MoneyTransaction transaction,
  AppDateFormatter dates,
  String Function(Money) money,
  String Function(String) isolate,
) {
  final amount = money(transaction.amount);
  final what = transaction.direction == TransactionDirection.given
      ? l10n.statementIGave(amount)
      : l10n.statementYouGave(amount);
  final repayment = transaction.kind == TransactionKind.repayment
      ? ' (${l10n.repaymentLabel})'
      : '';
  return '${isolate(dates.format(transaction.date))}: $what$repayment';
}
