import '../../../core/date/app_date_formatter.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/money/egp_formatter.dart';
import '../../../core/money/money.dart';
import '../domain/entities/money_transaction.dart';
import '../domain/services/running_balance.dart';

/// The statement of account the user sends to a person, worded for the
/// person receiving it ("you" is them).
///
/// It lists only rows that count toward the balance, oldest first, and ends
/// with what is left in each currency, so the lines always add up to the
/// totals. Notes are left out: they are the user's own and may be private.
class PersonStatement {
  const PersonStatement({
    required this.title,
    required this.asOf,
    required this.lines,
    required this.closing,
  });

  factory PersonStatement.of({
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

    String what(MoneyTransaction t) {
      final amount = money(t.amount);
      if (t.isForgiven) {
        return t.direction == TransactionDirection.received
            ? l10n.statementILetGo(amount)
            : l10n.statementYouLetGo(amount);
      }
      final moved = t.direction == TransactionDirection.given
          ? l10n.statementIGave(amount)
          : l10n.statementYouGave(amount);
      return t.kind == TransactionKind.repayment
          ? '$moved (${l10n.repaymentLabel})'
          : moved;
    }

    final counted = history.where(countsInBalance).toList();
    final nets = <Currency, Money>{
      for (final net in runningBalances(counted).nonNulls) net.currency: net,
    }.values;

    return PersonStatement(
      title: l10n.statementTitle(personName),
      asOf: l10n.statementAsOf(isolate(dates.format(asOf))),
      lines: [
        for (final t in counted)
          (date: isolate(dates.format(t.date)), what: what(t)),
      ],
      closing: [
        for (final net in nets)
          if (net.isPositive)
            l10n.statementYouOweMe(money(net))
          else if (net.isNegative)
            l10n.statementIOweYou(money(net)),
        if (nets.every((net) => net.isZero)) l10n.statementSettled,
      ],
    );
  }

  final String title;
  final String asOf;

  /// Oldest first.
  final List<({String date, String what})> lines;

  /// What is left, one line per currency.
  final List<String> closing;

  /// Plain text, so it works in any messaging app.
  String toText() => [
    title,
    asOf,
    '',
    for (final line in lines) '${line.date}: ${line.what}',
    '',
    ...closing,
  ].join('\n');
}
