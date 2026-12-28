import 'dart:math' as math;

import '../../../../core/money/money.dart';
import '../entities/money_transaction.dart';
import '../entities/upcoming_repayment.dart';
import 'running_balance.dart';

/// The loans in one person's [history] that have a due date and are not
/// fully paid back, soonest first.
///
/// Repayments are recorded against the person, not against one loan, so
/// they are taken to settle the loan due first, and loans with no due date
/// last. Together the remaining amounts therefore never exceed what the
/// balance says is owed. Currencies are kept apart: no rate is needed.
List<UpcomingRepayment> upcomingRepaymentsOf({
  required String personId,
  required String personName,
  required List<MoneyTransaction> history,
}) {
  final counted = history.where(countsInBalance).toList();
  final nets = <Currency, Money>{
    for (final net in runningBalances(counted).nonNulls) net.currency: net,
  };
  final result = <UpcomingRepayment>[];
  for (final MapEntry(key: currency, value: net) in nets.entries) {
    if (net.isZero) continue;
    final direction = net.isPositive
        ? TransactionDirection.given
        : TransactionDirection.received;
    final loans = [
      for (final t in counted)
        if (t.kind == TransactionKind.initialExchange &&
            t.direction == direction &&
            t.amount.currency == currency)
          t,
    ]..sort(_dueFirst);
    // The unpaid part belongs to the loans settled last.
    var unpaid = net.abs().minorUnits;
    for (final loan in loans.reversed) {
      if (unpaid == 0) break;
      final remaining = math.min(unpaid, loan.amount.minorUnits);
      unpaid -= remaining;
      final dueDate = loan.dueDate;
      if (dueDate == null) continue;
      result.add(
        UpcomingRepayment(
          transactionId: loan.id,
          personId: personId,
          personName: personName,
          direction: direction,
          remaining: Money.fromMinorUnits(remaining, currency),
          dueDate: dueDate,
        ),
      );
    }
  }
  return result..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}

int _dueFirst(MoneyTransaction a, MoneyTransaction b) {
  final (dueA, dueB) = (a.dueDate, b.dueDate);
  if (dueA != null && dueB != null) {
    final byDue = dueA.compareTo(dueB);
    if (byDue != 0) return byDue;
  } else if (dueA != null || dueB != null) {
    return dueA != null ? -1 : 1;
  }
  final byDate = a.date.compareTo(b.date);
  return byDate != 0 ? byDate : a.id.compareTo(b.id);
}
