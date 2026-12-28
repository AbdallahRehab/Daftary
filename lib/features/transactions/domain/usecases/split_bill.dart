import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/money/money.dart';
import '../entities/money_transaction.dart';
import '../repositories/transactions_repository.dart';

/// Records a bill the user paid for others: each person's share as money
/// given to them (024).
@injectable
class SplitBill {
  const SplitBill(this._repository);

  final TransactionsRepository _repository;

  /// [shares] is each person's id and what they owe. Stops at the first
  /// failure; calling again with the same [billId] records only the shares
  /// still missing.
  Future<Either<Failure, Unit>> call({
    required String billId,
    required Map<String, Money> shares,
    required DateTime date,
    String? note,
  }) async {
    for (final MapEntry(key: personId, value: share) in shares.entries) {
      final result = await _repository.addTransaction(
        idempotencyKey: 'split:$billId:$personId',
        personId: personId,
        amount: share,
        direction: TransactionDirection.given,
        date: date,
        note: note,
      );
      if (result.isLeft()) return result.map((_) => unit);
    }
    return const Right(unit);
  }
}
