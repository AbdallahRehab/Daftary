import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:daftary/core/error/failure.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/people/domain/entities/person.dart';
import 'package:daftary/features/people/domain/repositories/people_repository.dart';
import 'package:daftary/features/people/domain/usecases/archive_person.dart';
import 'package:daftary/features/people/domain/usecases/restore_person.dart';
import 'package:daftary/features/people/domain/usecases/watch_active_people.dart';
import 'package:daftary/features/people/presentation/cubit/person_list_cubit.dart';
import 'package:daftary/features/people/presentation/cubit/person_list_state.dart';
import 'package:daftary/features/transactions/domain/entities/person_balance.dart';
import 'package:daftary/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:daftary/features/transactions/domain/usecases/watch_person_balances.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/stub_person_balances.dart';
import '../../../../helpers/watch_stubs.dart';

class MockPeopleRepository extends Mock implements PeopleRepository {}

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

void main() {
  late MockPeopleRepository peopleRepository;
  late MockTransactionsRepository transactionsRepository;
  late FakeTableChanges changes;

  final now = DateTime(2026);
  final ahmed = Person(
    id: 'p1',
    name: 'Ahmed',
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );
  final sara = Person(
    id: 'p2',
    name: 'Sara',
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    peopleRepository = MockPeopleRepository();
    transactionsRepository = MockTransactionsRepository();
    changes = FakeTableChanges();
    stubPersonBalancesFromSingle(transactionsRepository);
    stubPeopleWatches(peopleRepository, changes);
    stubTransactionsWatches(transactionsRepository, changes);
  });

  tearDown(() => changes.close());

  PersonListCubit buildCubit() => PersonListCubit(
    WatchActivePeople(peopleRepository),
    WatchPersonBalances(transactionsRepository),
    ArchivePerson(peopleRepository),
    RestorePerson(peopleRepository),
  );

  blocTest<PersonListCubit, PersonListState>(
    'subscribe() lists active people with their balances',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right([ahmed, sara]));
      when(() => transactionsRepository.getPersonBalance('p1')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p1', net: Money.egp(150000))),
      );
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) => cubit.subscribe(),
    verify: (cubit) {
      expect(cubit.state.status, PersonListStatus.success);
      expect(cubit.state.items, hasLength(2));
      expect(
        cubit.state.items.map((i) => i.person.id),
        containsAll(['p1', 'p2']),
      );
    },
  );

  test('sorting by amount puts the largest balance first, whichever way it '
      'goes, and one with no exchange rate last', () {
    PersonListItem item(Person person, PersonBalance balance) =>
        PersonListItem(person: person, balance: balance);
    final omar = Person(
      id: 'p3',
      name: 'Omar',
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final state = PersonListState(
      items: [
        item(ahmed, const PersonBalance(personId: 'p1', net: Money.egp(100))),
        item(
          omar,
          const PersonBalance.blocked(
            personId: 'p3',
            nativeNets: [Money.fromMinorUnits(900000, Currency.usd)],
            missingRatesFor: [Currency.usd],
          ),
        ),
        item(sara, const PersonBalance(personId: 'p2', net: Money.egp(-500))),
      ],
    );

    expect(state.sortedItems, state.items);
    expect(
      state
          .copyWith(sort: PersonSort.amount)
          .sortedItems
          .map((i) => i.person.name),
      ['Sara', 'Ahmed', 'Omar'],
    );
  });

  blocTest<PersonListCubit, PersonListState>(
    'nameQueryChanged filters active people by name (FR-019)',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: 'Sara',
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right([sara]));
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) => cubit.nameQueryChanged('Sara'),
    wait: const Duration(milliseconds: 10),
    verify: (cubit) {
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.person.name, 'Sara');
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'clearFilters resets the name query and the status filter and reloads '
    'the unfiltered list',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: any(named: 'nameQuery'),
          statusFilter: any(named: 'statusFilter'),
        ),
      ).thenAnswer((_) async => const Right([]));
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right([sara]));
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) async {
      cubit
        ..nameQueryChanged('zzz')
        ..statusFilterChanged(RelationshipStatus.settled);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      cubit.clearFilters();
    },
    wait: const Duration(milliseconds: 20),
    verify: (cubit) {
      expect(cubit.state.nameQuery, '');
      expect(cubit.state.statusFilter, isNull);
      expect(cubit.state.items.single.person.name, 'Sara');
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'statusFilterChanged filters active people by RelationshipStatus (FR-019)',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: RelationshipStatus.youOweThem,
        ),
      ).thenAnswer((_) async => Right([sara]));
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) => cubit.statusFilterChanged(RelationshipStatus.youOweThem),
    wait: const Duration(milliseconds: 10),
    verify: (cubit) {
      expect(cubit.state.statusFilter, RelationshipStatus.youOweThem);
      expect(cubit.state.items.single.person.id, 'p2');
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'subscribe() re-reads the current nameQuery/statusFilter rather than '
    'resetting them (005-archive-state-refresh research.md Decision 4)',
    build: buildCubit,
    seed: () => const PersonListState(
      nameQuery: 'Sara',
      statusFilter: RelationshipStatus.youOweThem,
    ),
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: 'Sara',
          statusFilter: RelationshipStatus.youOweThem,
        ),
      ).thenAnswer((_) async => Right([sara]));
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) => cubit.subscribe(),
    verify: (cubit) {
      verify(
        () => peopleRepository.searchActivePeople(
          nameQuery: 'Sara',
          statusFilter: RelationshipStatus.youOweThem,
        ),
      ).called(1);
      expect(cubit.state.nameQuery, 'Sara');
      expect(cubit.state.statusFilter, RelationshipStatus.youOweThem);
      expect(cubit.state.items.single.person.id, 'p2');
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'archive(id) is a no-op re-entrancy guard while already processing the '
    'same id (FR-006)',
    build: buildCubit,
    seed: () => const PersonListState(
      status: PersonListStatus.success,
      processingPersonId: 'p1',
    ),
    act: (cubit) => cubit.archive('p1'),
    verify: (_) {
      verifyNever(() => peopleRepository.archivePerson(any()));
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'archive(id) sets processingPersonId while in flight, drops the row on '
    'success without a reload, and clears processingPersonId',
    build: buildCubit,
    seed: () => PersonListState(
      status: PersonListStatus.success,
      items: [
        PersonListItem(
          person: ahmed,
          balance: const PersonBalance(personId: 'p1', net: Money.egp(0)),
        ),
      ],
    ),
    setUp: () {
      when(
        () => peopleRepository.archivePerson('p1'),
      ).thenAnswer((_) async => const Right(unit));
    },
    act: (cubit) => cubit.archive('p1'),
    expect: () => [
      isA<PersonListState>().having(
        (s) => s.processingPersonId,
        'processingPersonId',
        'p1',
      ),
      isA<PersonListState>()
          .having((s) => s.items, 'items', isEmpty)
          .having((s) => s.processingPersonId, 'processingPersonId', isNull)
          .having((s) => s.lastArchived, 'lastArchived', ahmed),
    ],
    verify: (_) {
      verifyNever(
        () => peopleRepository.searchActivePeople(
          nameQuery: any(named: 'nameQuery'),
          statusFilter: any(named: 'statusFilter'),
        ),
      );
    },
  );

  test('an archive made elsewhere reaches a subscribed list with no reload '
      '(021 FR-031)', () async {
    var active = [ahmed, sara];
    when(
      () => peopleRepository.searchActivePeople(
        nameQuery: null,
        statusFilter: null,
      ),
    ).thenAnswer((_) async => Right(active));
    when(() => transactionsRepository.getPersonBalance(any())).thenAnswer(
      (invocation) async => Right(
        PersonBalance(
          personId: invocation.positionalArguments.first as String,
          net: const Money.egp(0),
        ),
      ),
    );
    final cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.subscribe();
    expect(cubit.state.items, hasLength(2));

    // Another screen archives Sara; only the table notification arrives.
    active = [ahmed];
    changes.notify();
    await pumpEventQueue();

    expect(cubit.state.items.map((i) => i.person), [ahmed]);
  });

  blocTest<PersonListCubit, PersonListState>(
    'a failed archive() leaves the person in the list, sets an error '
    'message, and clears processingPersonId so the control is tappable '
    'again (FR-007)',
    build: buildCubit,
    seed: () => const PersonListState(status: PersonListStatus.success),
    setUp: () {
      when(
        () => peopleRepository.archivePerson('p1'),
      ).thenAnswer((_) async => const Left(CacheFailure('DB unavailable')));
    },
    act: (cubit) => cubit.archive('p1'),
    expect: () => [
      isA<PersonListState>().having(
        (s) => s.processingPersonId,
        'processingPersonId',
        'p1',
      ),
      isA<PersonListState>()
          .having(
            (s) => s.failure,
            'failure',
            const CacheFailure('DB unavailable'),
          )
          .having((s) => s.processingPersonId, 'processingPersonId', isNull),
    ],
    verify: (_) {
      verifyNever(
        () => peopleRepository.searchActivePeople(
          nameQuery: any(named: 'nameQuery'),
          statusFilter: any(named: 'statusFilter'),
        ),
      );
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'surfaces a failure when the repository call fails',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer(
        (_) async =>
            const Left<Failure, List<Person>>(CacheFailure('DB unavailable')),
      );
    },
    act: (cubit) => cubit.subscribe(),
    expect: () => [
      isA<PersonListState>(),
      isA<PersonListState>().having(
        (s) => s.status,
        'status',
        PersonListStatus.failure,
      ),
    ],
  );

  blocTest<PersonListCubit, PersonListState>(
    'lists a person whose balance is blocked on a missing rate, with an '
    'unknown status, without failing (018 FR-009)',
    build: buildCubit,
    setUp: () {
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right([ahmed, sara]));
      when(() => transactionsRepository.getPersonBalance('p1')).thenAnswer(
        (_) async => const Right(
          PersonBalance.blocked(
            personId: 'p1',
            nativeNets: [
              Money.egp(1000),
              Money.fromMinorUnits(-500, Currency.usd),
            ],
            missingRatesFor: [Currency.usd],
          ),
        ),
      );
      when(() => transactionsRepository.getPersonBalance('p2')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p2', net: Money.egp(-50000))),
      );
    },
    act: (cubit) => cubit.subscribe(),
    verify: (cubit) {
      expect(cubit.state.status, PersonListStatus.success);
      final blocked = cubit.state.items.firstWhere((i) => i.person.id == 'p1');
      expect(blocked.balance.isBlocked, isTrue);
      expect(blocked.balance.status, isNull);
      expect(blocked.balance.missingRatesFor, [Currency.usd]);
    },
  );

  blocTest<PersonListCubit, PersonListState>(
    'a successful archive() reports the archived person once, so the page '
    'can offer Undo',
    build: buildCubit,
    seed: () => PersonListState(
      status: PersonListStatus.success,
      items: [
        PersonListItem(
          person: ahmed,
          balance: const PersonBalance(personId: 'p1', net: Money.egp(0)),
        ),
      ],
    ),
    setUp: () {
      when(
        () => peopleRepository.archivePerson('p1'),
      ).thenAnswer((_) async => const Right(unit));
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer((_) async => const Right([]));
    },
    act: (cubit) => cubit.archive('p1'),
    verify: (cubit) => expect(cubit.state.lastArchived, ahmed),
  );

  blocTest<PersonListCubit, PersonListState>(
    'undoArchive(id) restores the person and the subscription brings it '
    'back with no reload',
    build: buildCubit,
    setUp: () {
      var active = <Person>[];
      when(() => peopleRepository.restorePerson('p1')).thenAnswer((_) async {
        active = [ahmed];
        changes.notify();
        return const Right(unit);
      });
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: null,
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right(active));
      when(() => transactionsRepository.getPersonBalance('p1')).thenAnswer(
        (_) async =>
            const Right(PersonBalance(personId: 'p1', net: Money.egp(0))),
      );
    },
    act: (cubit) async {
      await cubit.subscribe();
      await cubit.undoArchive('p1');
    },
    wait: const Duration(milliseconds: 10),
    verify: (cubit) {
      verify(() => peopleRepository.restorePerson('p1')).called(1);
      expect(cubit.state.items.map((i) => i.person), [ahmed]);
      expect(cubit.state.lastArchived, isNull);
    },
  );

  test(
    'a superseded subscription never overwrites a newer one (fast typing)',
    () async {
      final slowSearch = Completer<Either<Failure, List<Person>>>();
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: 'A',
          statusFilter: null,
        ),
      ).thenAnswer((_) => slowSearch.future);
      when(
        () => peopleRepository.searchActivePeople(
          nameQuery: 'Ah',
          statusFilter: null,
        ),
      ).thenAnswer((_) async => Right([ahmed]));
      when(() => transactionsRepository.getPersonBalance(any())).thenAnswer(
        (invocation) async => Right(
          PersonBalance(
            personId: invocation.positionalArguments.first as String,
            net: const Money.egp(0),
          ),
        ),
      );

      final cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.nameQueryChanged('A');
      cubit.nameQueryChanged('Ah');
      await pumpEventQueue();
      expect(cubit.state.items.map((i) => i.person), [ahmed]);

      // The older "A" search finishes last, with a different result.
      slowSearch.complete(Right([ahmed, sara]));
      await pumpEventQueue();
      expect(cubit.state.items.map((i) => i.person), [ahmed]);
    },
  );
}
