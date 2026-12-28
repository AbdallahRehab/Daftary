import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failure.dart';
import '../entities/upcoming_repayment.dart';
import '../repositories/transactions_repository.dart';

/// Every unpaid loan with a due date, soonest (or most overdue) first, live
/// (024).
@injectable
class WatchUpcomingRepayments {
  const WatchUpcomingRepayments(this._repository);

  final TransactionsRepository _repository;

  Stream<Either<Failure, List<UpcomingRepayment>>> call() =>
      _repository.watchUpcomingRepayments();
}
