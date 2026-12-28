import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';

/// How often a gam'eya is paid. The names are the stored values.
enum GameyaRepeat { weekly, monthly }

/// A gam'eya the user is in (024): everyone pays the same installment every
/// time, and each time one member takes the whole pot.
class Gameya extends Equatable {
  const Gameya({
    required this.id,
    required this.name,
    required this.installment,
    required this.members,
    required this.myTurn,
    required this.repeats,
    required this.startDate,
    this.paidTurns = const {},
  }) : assert(members >= 2, 'a gam\'eya has at least two members'),
       assert(myTurn >= 1 && myTurn <= members, 'the turn is a member\'s');

  final String id;
  final String name;
  final Money installment;

  /// Also how many times it is paid: one pot for each member.
  final int members;

  /// The user's place in the order, from 1.
  final int myTurn;
  final GameyaRepeat repeats;
  final DateTime startDate;

  /// The installments the user has paid, from 1.
  final Set<int> paidTurns;

  /// What the user takes on their turn, their own installment included.
  Money get pot => installments(members);
  Money get paid => installments(paidTurns.length);
  Money get left => installments(members - paidTurns.length);

  DateTime get myDate => dateOf(myTurn);
  bool get isFullyPaid => paidTurns.length >= members;

  /// When installment [turn] is paid and that member takes the pot. A
  /// monthly one that starts on the 31st falls on the last day of a shorter
  /// month.
  DateTime dateOf(int turn) {
    final steps = turn - 1;
    switch (repeats) {
      case GameyaRepeat.weekly:
        return DateTime(
          startDate.year,
          startDate.month,
          startDate.day + 7 * steps,
        );
      case GameyaRepeat.monthly:
        final month = startDate.month + steps;
        final lastDay = DateTime(startDate.year, month + 1, 0).day;
        return DateTime(
          startDate.year,
          month,
          startDate.day < lastDay ? startDate.day : lastDay,
        );
    }
  }

  /// The installments due on or before [day] and not paid, oldest first.
  List<int> unpaidOn(DateTime day) {
    final today = DateTime(day.year, day.month, day.day);
    return [
      for (var turn = 1; turn <= members; turn++)
        if (!paidTurns.contains(turn) && !dateOf(turn).isAfter(today)) turn,
    ];
  }

  /// The first installment not paid, or `null` when all are.
  int? get nextTurn {
    for (var turn = 1; turn <= members; turn++) {
      if (!paidTurns.contains(turn)) return turn;
    }
    return null;
  }

  Money installments(int count) => Money.fromMinorUnits(
    installment.minorUnits * count,
    installment.currency,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    installment,
    members,
    myTurn,
    repeats,
    startDate,
    paidTurns,
  ];
}
