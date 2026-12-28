import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../transactions/domain/entities/person_balance.dart';
import '../../domain/entities/person.dart';

enum PersonListStatus { loading, success, failure }

/// The order of the active-people list (024).
enum PersonSort {
  /// A to Z, as the list is read from the database.
  name,

  /// The largest balance first, whichever way it goes. One that cannot be
  /// totalled for lack of an exchange rate comes after those that can.
  amount,
}

/// One row of the active-people list: a [Person] paired with the balance
/// used both to render its status badge and to satisfy the FR-019 status
/// filter.
class PersonListItem extends Equatable {
  const PersonListItem({required this.person, required this.balance});

  final Person person;
  final PersonBalance balance;

  @override
  List<Object?> get props => [person, balance];
}

/// Immutable state for [PersonListCubit] (constitution Principle IV).
class PersonListState extends Equatable {
  const PersonListState({
    this.status = PersonListStatus.loading,
    this.items = const [],
    this.nameQuery = '',
    this.statusFilter,
    this.sort = PersonSort.name,
    this.failure,
    this.processingPersonId,
    this.lastArchived,
  });

  final PersonListStatus status;
  final List<PersonListItem> items;
  final String nameQuery;
  final RelationshipStatus? statusFilter;
  final PersonSort sort;
  final Failure? failure;

  /// Non-null while an `archive()` call is in flight for that person id;
  /// `archive()` is a no-op re-entrancy guard when called again with the
  /// same id while it is already set (FR-006). Cleared once the use case
  /// call (success or failure) completes.
  final String? processingPersonId;

  /// The person a just-completed `archive()` removed from the list. Set for
  /// a single emission (every `copyWith` clears it unless passed again) so
  /// the page shows exactly one Undo snackbar per archive.
  final Person? lastArchived;

  bool get isLoading => status == PersonListStatus.loading;

  /// [items] in the chosen [sort] order. People with equal balances keep
  /// their name order.
  List<PersonListItem> get sortedItems {
    if (sort == PersonSort.name) return items;
    int size(PersonListItem item) => item.balance.net?.minorUnits.abs() ?? -1;
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final bySize = size(b.$2).compareTo(size(a.$2));
        return bySize != 0 ? bySize : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in indexed) item];
  }

  PersonListState copyWith({
    PersonListStatus? status,
    List<PersonListItem>? items,
    String? nameQuery,
    RelationshipStatus? statusFilter,
    bool clearStatusFilter = false,
    PersonSort? sort,
    Failure? failure,
    String? processingPersonId,
    bool clearProcessingPersonId = false,
    Person? lastArchived,
  }) {
    return PersonListState(
      status: status ?? this.status,
      items: items ?? this.items,
      nameQuery: nameQuery ?? this.nameQuery,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      sort: sort ?? this.sort,
      failure: failure,
      processingPersonId: clearProcessingPersonId
          ? null
          : (processingPersonId ?? this.processingPersonId),
      lastArchived: lastArchived,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    nameQuery,
    statusFilter,
    sort,
    failure,
    processingPersonId,
    lastArchived,
  ];
}
