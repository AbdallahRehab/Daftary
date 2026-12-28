import 'dart:convert';

import 'package:daftary/core/database/app_database.dart';
import 'package:daftary/core/sync/sync_entity_type.dart';
import 'package:daftary/core/sync/sync_mapper_registry.dart';
import 'package:daftary/features/transactions/data/sync/money_transaction_sync_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mapper = MoneyTransactionSyncMapper();

  const date = 1790000000000;
  final row = MoneyTransaction(
    id: 't1',
    idempotencyKey: 'k1',
    personId: 'p1',
    amountMinorUnits: 150000,
    currencyCode: 'USD',
    direction: 'given',
    kind: 'initialExchange',
    date: date,
    note: 'Lunch',
    countsTowardBalance: true,
    source: 'manual',
    createdAt: 1790000003120,
    editedAt: 1790000100000,
    deletedAt: null,
  );

  /// Encode → JSON text → decode, as a real push/pull would.
  Map<String, Object?> overTheWire(Map<String, Object?> m) =>
      jsonDecode(jsonEncode(m)) as Map<String, Object?>;

  /// B1: a date is a calendar day, so a download restores local midnight.
  int dayOf(int epochMs) {
    final d = DateTime.fromMillisecondsSinceEpoch(epochMs);
    return DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
  }

  test('is the money_transaction mapper', () {
    expect(mapper.type, SyncEntityType.moneyTransaction);
  });

  test('emits the contract wire shape', () {
    final wire = mapper.toWire(row);
    final local = DateTime.fromMillisecondsSinceEpoch(date);
    expect(wire, {
      'id': 't1',
      'idempotency_key': 'k1',
      'person_id': 'p1',
      'amount_minor': '150000',
      'currency_code': 'USD',
      'direction': 'given',
      'kind': 'initialExchange',
      'occurred_at': DateTime.fromMillisecondsSinceEpoch(
        date,
        isUtc: true,
      ).toIso8601String(),
      'occurred_on': SyncWire.localDay(local),
      'tz_offset_minutes': local.timeZoneOffset.inMinutes,
      'note': 'Lunch',
      'occasion_id': null,
      'counts_toward_balance': true,
      'source': 'manual',
      'ocr_scan_id': null,
      'edited_at': '2026-09-21T14:15:00.000Z',
      'deleted_at': null,
      'client_created_at': '2026-09-21T14:13:23.120Z',
      'client_updated_at': '2026-09-21T14:15:00.000Z',
      'due_on': null,
    });
    expect(wire['occurred_at'], endsWith('Z'));
    expect(wire['occurred_on'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
  });

  test('round-trips losslessly', () {
    expect(
      mapper.fromWire(overTheWire(mapper.toWire(row))),
      row.copyWith(date: dayOf(row.date)).toCompanion(false),
    );
  });

  test('024: the due date travels as a calendar day and round-trips', () {
    final due = DateTime(2026, 11, 1).millisecondsSinceEpoch;
    final wire = overTheWire(
      mapper.toWire(
        row.copyWith(dueDate: Value(due), editedAt: const Value(null)),
      ),
    );
    expect(wire['due_on'], '2026-11-01');
    expect(mapper.fromWire(wire).dueDate, Value(due));
  });

  test('024: an edited row sends a cleared due date; a never-edited row '
      'without one keeps its old shape', () {
    expect(mapper.toWire(row), containsPair('due_on', null));
    expect(
      mapper.toWire(row.copyWith(editedAt: const Value(null))),
      isNot(contains('due_on')),
    );
  });

  test('024: no key from an older server keeps the local due date; a null '
      'clears it; a malformed day is refused', () {
    final local = row.copyWith(dueDate: const Value(1793480400000));
    final wire = overTheWire(mapper.toWire(row));
    expect(
      mapper
          .fromWire({...wire}..remove('due_on'), existingLocal: local)
          .dueDate,
      const Value(1793480400000),
    );
    expect(
      mapper.fromWire(wire, existingLocal: local).dueDate,
      const Value<int?>(null),
    );
    expect(
      () => mapper.fromWire({...wire, 'due_on': 'soon'}),
      throwsFormatException,
    );
  });

  test('an amount above 2^53 round-trips losslessly as a string', () {
    final big = row.copyWith(amountMinorUnits: 9007199254740993);
    final wire = overTheWire(mapper.toWire(big));
    expect(wire['amount_minor'], '9007199254740993');
    expect(
      mapper.fromWire(wire).amountMinorUnits,
      const Value(9007199254740993),
    );
  });

  test('also accepts an integer amount (jsonb bigint on pull)', () {
    final wire = mapper.toWire(row)..['amount_minor'] = 9007199254740993;
    expect(
      mapper.fromWire(wire).amountMinorUnits,
      const Value(9007199254740993),
    );
  });

  test('a soft-deleted repayment round-trips with deleted_at', () {
    final deleted = row.copyWith(
      kind: 'repayment',
      direction: 'received',
      deletedAt: const Value(1790000200000),
    );
    final wire = overTheWire(mapper.toWire(deleted));
    expect(wire['deleted_at'], '2026-09-21T14:16:40.000Z');
    expect(wire['client_updated_at'], wire['deleted_at']);
    expect(
      mapper.fromWire(wire),
      deleted.copyWith(date: dayOf(deleted.date)).toCompanion(false),
    );
  });

  test('rejects unknown direction or kind values', () {
    expect(
      () => mapper.fromWire(mapper.toWire(row)..['direction'] = 'lent'),
      throwsFormatException,
    );
    expect(
      () => mapper.fromWire(mapper.toWire(row)..['kind'] = 'initial_exchange'),
      throwsFormatException,
    );
  });

  test('B1: fromWire builds the date from occurred_on, in any device time '
      'zone', () {
    final wire = {
      ...overTheWire(mapper.toWire(row)),
      'occurred_on': '2026-10-01',
      'occurred_at': '2026-09-30T21:00:00.000Z',
      'tz_offset_minutes': 180,
    };
    expect(
      DateTime.fromMillisecondsSinceEpoch(mapper.fromWire(wire).date.value),
      DateTime(2026, 10, 1),
    );
  });

  test('B1: without occurred_on the date comes from occurred_at', () {
    final wire = {
      ...overTheWire(mapper.toWire(row)),
      'occurred_at': '2026-09-30T21:00:00.000Z',
    }..remove('occurred_on');
    expect(
      mapper.fromWire(wire).date.value,
      DateTime.utc(2026, 9, 30, 21).millisecondsSinceEpoch,
    );
  });

  group('import_source (023, sync-wire-027 §3)', () {
    final sms = row.copyWith(importSource: const Value('sms'));

    /// The wire of a pre-027 server row of [r]: the key is absent.
    Map<String, Object?> withoutKey(MoneyTransaction r) =>
        overTheWire(mapper.toWire(r))..remove('import_source');

    test('toWire omits the key when the row has no provenance', () {
      expect(mapper.toWire(row).containsKey('import_source'), isFalse);
    });

    test("toWire adds exactly the key when the row is 'sms', and keeps "
        "source 'manual'", () {
      final wire = mapper.toWire(sms);
      expect(wire, {...mapper.toWire(row), 'import_source': 'sms'});
      expect(wire['source'], 'manual');
    });

    test("an 'sms' row round-trips losslessly", () {
      expect(
        mapper.fromWire(overTheWire(mapper.toWire(sms))),
        sms.copyWith(date: dayOf(sms.date)).toCompanion(false),
      );
    });

    test('with no local row, an absent or null key reads as null', () {
      expect(mapper.fromWire(withoutKey(row)).importSource, const Value(null));
      expect(
        mapper.fromWire({
          ...withoutKey(row),
          'import_source': null,
        }).importSource,
        const Value(null),
      );
    });

    test("a pull with the key absent keeps a local 'sms'", () {
      expect(
        mapper.fromWire(withoutKey(row), existingLocal: sms).importSource,
        const Value('sms'),
      );
    });

    test("a pull with the key present and null keeps a local 'sms'", () {
      expect(
        mapper.fromWire({
          ...withoutKey(row),
          'import_source': null,
        }, existingLocal: sms).importSource,
        const Value('sms'),
      );
    });

    test("a pull with 'sms' sets it over a local row without provenance", () {
      expect(
        mapper
            .fromWire(overTheWire(mapper.toWire(sms)), existingLocal: row)
            .importSource,
        const Value('sms'),
      );
    });

    test('an unknown string is stored as-is, never rejected', () {
      expect(
        mapper.fromWire({
          ...withoutKey(row),
          'import_source': 'wallet',
        }).importSource,
        const Value('wallet'),
      );
    });

    test('a non-string value is a FormatException like every other field', () {
      expect(
        () => mapper.fromWire({...withoutKey(row), 'import_source': 1}),
        throwsFormatException,
      );
    });
  });

  test('024: a forgiven repayment travels, and is never downgraded', () {
    final forgiven = row.copyWith(isForgiven: const Value(true));
    expect(mapper.toWire(row), isNot(contains('is_forgiven')));
    final wire = overTheWire(mapper.toWire(forgiven));
    expect(wire['is_forgiven'], isTrue);
    expect(mapper.fromWire(wire).isForgiven, const Value(true));
    expect(
      mapper.fromWire({
        ...wire,
        'is_forgiven': null,
      }, existingLocal: forgiven).isForgiven,
      const Value(true),
    );
  });
}
