import 'package:equatable/equatable.dart';

import '../../../../core/money/money.dart';
import 'finance_entry_type.dart';

/// How often a [RecurringEntry] comes round. The names are the stored
/// values.
enum EntryRepeat { weekly, monthly }

/// Income or an expense that repeats, such as rent or a salary (024). It is
/// a reminder of what to record: each occurrence becomes a `FinanceEntry`
/// only when the user says so, because a rent that is due is not yet paid.
class RecurringEntry extends Equatable {
  const RecurringEntry({
    required this.id,
    required this.type,
    required this.categoryId,
    required this.amount,
    required this.repeats,
    required this.anchorDay,
    required this.nextDate,
    this.categoryName,
    this.categoryIcon,
    this.note,
  });

  final String id;
  final FinanceEntryType type;
  final String categoryId;

  /// The category's stored name and icon key; `null` once it is deleted.
  final String? categoryName;
  final String? categoryIcon;
  final Money amount;
  final String? note;
  final EntryRepeat repeats;

  /// The day of the month a monthly one started on.
  final int anchorDay;

  /// The next occurrence not yet recorded or skipped, date-only.
  final DateTime nextDate;

  bool isDueOn(DateTime day) =>
      !nextDate.isAfter(DateTime(day.year, day.month, day.day));

  /// The occurrence after [nextDate].
  DateTime get following => nextOccurrence(nextDate, repeats, anchorDay);

  @override
  List<Object?> get props => [
    id,
    type,
    categoryId,
    categoryName,
    categoryIcon,
    amount,
    note,
    repeats,
    anchorDay,
    nextDate,
  ];
}

/// The occurrence after [date]. A monthly one that began on the 31st falls on
/// the last day of a shorter month and returns to the 31st afterwards.
DateTime nextOccurrence(DateTime date, EntryRepeat repeats, int anchorDay) {
  switch (repeats) {
    case EntryRepeat.weekly:
      return DateTime(date.year, date.month, date.day + 7);
    case EntryRepeat.monthly:
      final lastDay = DateTime(date.year, date.month + 2, 0).day;
      return DateTime(
        date.year,
        date.month + 1,
        anchorDay < lastDay ? anchorDay : lastDay,
      );
  }
}
