import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart' as db;
import '../../../../core/database/watch_tables.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/gameya.dart';
import '../../domain/repositories/gameya_repository.dart';

@LazySingleton(as: GameyaRepository)
class GameyaRepositoryImpl implements GameyaRepository {
  GameyaRepositoryImpl(this._db);

  /// Enough for any real one, and keeps the schedule a readable list.
  static const int maxMembers = 60;

  final db.AppDatabase _db;

  @override
  Stream<List<Gameya>> watchAll() => _db
      .changesOf({_db.gameyas, _db.gameyaPayments})
      .asyncMap((_) => _all());

  Future<List<Gameya>> _all() async {
    final rows =
        await (_db.select(_db.gameyas)..orderBy([
              (t) => db.OrderingTerm.desc(t.createdAt),
              (t) => db.OrderingTerm.asc(t.id),
            ]))
            .get();
    final paid = <String, Set<int>>{};
    for (final payment in await _db.select(_db.gameyaPayments).get()) {
      (paid[payment.gameyaId] ??= {}).add(payment.turn);
    }
    return [
      for (final row in rows)
        Gameya(
          id: row.id,
          name: row.name,
          installment: Money.fromMinorUnits(
            row.amountMinorUnits,
            Currency.fromCode(row.currencyCode),
          ),
          members: row.members,
          myTurn: row.myTurn,
          repeats: GameyaRepeat.values.byName(row.repeats),
          startDate: DateTime.fromMillisecondsSinceEpoch(row.startDate),
          paidTurns: paid[row.id] ?? const {},
        ),
    ];
  }

  @override
  Future<Either<Failure, Unit>> add({
    required String id,
    required String name,
    required Money installment,
    required int members,
    required int myTurn,
    required GameyaRepeat repeats,
    required DateTime startDate,
  }) async {
    if (name.trim().isEmpty ||
        !installment.isPositive ||
        members < 2 ||
        members > maxMembers ||
        myTurn < 1 ||
        myTurn > members) {
      return const Left(ValidationFailure("Not a valid gam'eya"));
    }
    return _write(
      () => _db
          .into(_db.gameyas)
          .insert(
            db.GameyasCompanion.insert(
              id: id,
              name: name.trim(),
              amountMinorUnits: installment.minorUnits,
              currencyCode: installment.currency.code,
              members: members,
              myTurn: myTurn,
              repeats: repeats.name,
              startDate: DateTime(
                startDate.year,
                startDate.month,
                startDate.day,
              ).millisecondsSinceEpoch,
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
            mode: db.InsertMode.insertOrIgnore,
          ),
    );
  }

  @override
  Future<Either<Failure, Unit>> setPaid(
    String id,
    int turn, {
    required bool paid,
  }) => _write(
    () => paid
        ? _db
              .into(_db.gameyaPayments)
              .insert(
                db.GameyaPaymentsCompanion.insert(
                  gameyaId: id,
                  turn: turn,
                  paidAt: DateTime.now().millisecondsSinceEpoch,
                ),
                mode: db.InsertMode.insertOrIgnore,
              )
        : (_db.delete(_db.gameyaPayments)..where(
                (t) => t.gameyaId.equals(id) & t.turn.equals(turn),
              ))
              .go(),
  );

  @override
  Future<Either<Failure, Unit>> delete(String id) => _write(
    () => _db.transaction(() async {
      await (_db.delete(
        _db.gameyaPayments,
      )..where((t) => t.gameyaId.equals(id))).go();
      await (_db.delete(_db.gameyas)..where((t) => t.id.equals(id))).go();
    }),
  );

  Future<Either<Failure, Unit>> _write(Future<Object?> Function() body) async {
    try {
      await body();
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure("Failed to save the gam'eya: $e"));
    }
  }
}
