import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'money_transaction.dart';

/// A loan with a due date that is not fully paid back yet (024).
class UpcomingRepayment extends Equatable {
  const UpcomingRepayment({
    required this.transactionId,
    required this.personId,
    required this.personName,
    required this.direction,
    required this.remaining,
    required this.dueDate,
  });

  final String transactionId;
  final String personId;
  final String personName;

  /// The loan's own direction: [TransactionDirection.given] means they are
  /// to pay the user back.
  final TransactionDirection direction;

  /// What is still unpaid of this loan, in its own currency.
  final Money remaining;

  /// Date-only.
  final DateTime dueDate;

  bool get theyPayYou => direction == TransactionDirection.given;

  bool isOverdueOn(DateTime now) =>
      dueDate.isBefore(DateTime(now.year, now.month, now.day));

  @override
  List<Object?> get props => [
    transactionId,
    personId,
    personName,
    direction,
    remaining,
    dueDate,
  ];
}
