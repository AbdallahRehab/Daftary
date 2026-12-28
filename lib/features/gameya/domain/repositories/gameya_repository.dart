import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/money/money.dart';
import '../entities/gameya.dart';

/// The gam'eyas kept on this device (024).
abstract class GameyaRepository {
  /// Every gam'eya, newest first; re-emits after each change.
  Stream<List<Gameya>> watchAll();

  /// Saves a new gam'eya. [id] comes from the form, so a retried save never
  /// makes a second one.
  Future<Either<Failure, Unit>> add({
    required String id,
    required String name,
    required Money installment,
    required int members,
    required int myTurn,
    required GameyaRepeat repeats,
    required DateTime startDate,
  });

  Future<Either<Failure, Unit>> setPaid(
    String id,
    int turn, {
    required bool paid,
  });

  /// Deletes the gam'eya and its payments.
  Future<Either<Failure, Unit>> delete(String id);
}
