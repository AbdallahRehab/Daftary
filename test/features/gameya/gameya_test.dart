import 'package:daftary/core/database/app_database.dart' hide isNull;
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/gameya/data/repositories/gameya_repository_impl.dart';
import 'package:daftary/features/gameya/domain/entities/gameya.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stream_recorder.dart';

void main() {
  Gameya gameya({
    GameyaRepeat repeats = GameyaRepeat.monthly,
    DateTime? start,
    Set<int> paid = const {},
  }) => Gameya(
    id: 'g',
    name: 'Work',
    installment: const Money.egp(100000),
    members: 5,
    myTurn: 3,
    repeats: repeats,
    startDate: start ?? DateTime(2026, 1, 31),
    paidTurns: paid,
  );

  group('Gameya', () {
    test('the pot, what is paid and what is left', () {
      final g = gameya(paid: {1, 2});
      expect(g.pot, const Money.egp(500000));
      expect(g.paid, const Money.egp(200000));
      expect(g.left, const Money.egp(300000));
      expect(g.nextTurn, 3);
      expect(gameya(paid: {1, 2, 3, 4, 5}).nextTurn, isNull);
    });

    test('monthly dates clamp to short months without drifting', () {
      final g = gameya();
      expect(
        [for (var t = 1; t <= 5; t++) g.dateOf(t)],
        [
          DateTime(2026, 1, 31),
          DateTime(2026, 2, 28),
          DateTime(2026, 3, 31),
          DateTime(2026, 4, 30),
          DateTime(2026, 5, 31),
        ],
      );
      expect(
        gameya(start: DateTime(2026, 11, 5)).dateOf(3),
        DateTime(2027, 1, 5),
      );
    });

    test('weekly dates are seven days apart', () {
      expect(
        gameya(
          repeats: GameyaRepeat.weekly,
          start: DateTime(2026, 1, 28),
        ).dateOf(2),
        DateTime(2026, 2, 4),
      );
    });

    test('unpaid counts the day itself, not the days after', () {
      final g = gameya(paid: {1});
      expect(g.unpaidOn(DateTime(2026, 2, 27, 23)), isEmpty);
      expect(g.unpaidOn(DateTime(2026, 2, 28, 8)), [2]);
      expect(g.unpaidOn(DateTime(2026, 4, 1)), [2, 3]);
    });
  });

  group('repository', () {
    late AppDatabase db;
    late GameyaRepositoryImpl repository;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repository = GameyaRepositoryImpl(db);
    });
    tearDown(() => db.close());

    Future<bool> add({String id = 'g', int members = 5, int turn = 3}) async =>
        (await repository.add(
          id: id,
          name: ' Work ',
          installment: const Money.egp(100000),
          members: members,
          myTurn: turn,
          repeats: GameyaRepeat.monthly,
          startDate: DateTime(2026, 1, 31, 15),
        )).isRight();

    test('saves once, ticks and unticks, and deletes with its '
        'payments', () async {
      expect(await add(), isTrue);
      expect(await add(), isTrue);
      expect(await repository.watchAll().first, [gameya()]);

      rightOf(await repository.setPaid('g', 1, paid: true));
      rightOf(await repository.setPaid('g', 1, paid: true));
      rightOf(await repository.setPaid('g', 2, paid: true));
      rightOf(await repository.setPaid('g', 2, paid: false));
      expect((await repository.watchAll().first).single.paidTurns, {1});

      rightOf(await repository.delete('g'));
      expect(await repository.watchAll().first, isEmpty);
      expect(await db.select(db.gameyaPayments).get(), isEmpty);
    });

    test('refuses a turn outside the members', () async {
      expect(await add(turn: 6), isFalse);
      expect(await add(turn: 0), isFalse);
      expect(await add(members: 1, turn: 1), isFalse);
      expect(await repository.watchAll().first, isEmpty);
    });
  });
}
