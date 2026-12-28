import 'dart:convert';
import 'dart:io';

import 'package:daftary/core/database/app_database.dart' hide isNull;
import 'package:daftary/core/database/data_backup.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stream_recorder.dart';

/// 024: a backup brings every record back, and a bad one changes nothing.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  AppDatabase open() {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Future<void> addPerson(AppDatabase db, String id, String name) => db
      .into(db.people)
      .insert(
        PeopleCompanion.insert(
          id: id,
          name: name,
          normalizedName: name.toLowerCase(),
          createdAt: 1,
          updatedAt: 1,
        ),
      );

  Future<void> addLoan(AppDatabase db, String id, String personId) => db
      .into(db.moneyTransactions)
      .insert(
        MoneyTransactionsCompanion.insert(
          id: id,
          idempotencyKey: 'k-$id',
          personId: personId,
          amountMinorUnits: 9007199254740993,
          direction: 'given',
          kind: 'initialExchange',
          date: 1760000000000,
          note: const Value("lunch 'n tea; غدا"),
          createdAt: 1,
        ),
      );

  /// As the file does it: through JSON text.
  Future<Map<String, Object?>> backupOf(AppDatabase db) async =>
      jsonDecode(jsonEncode(await db.readBackup())) as Map<String, Object?>;

  test('every table is either backed up or left out on purpose', () {
    final db = open();
    final backedUp = {for (final t in db.backupTables) t.actualTableName};
    expect(backedUp.intersection(localOnlyBackupExclusions), isEmpty);
    expect(
      {...backedUp, ...localOnlyBackupExclusions},
      {for (final t in db.allTables) t.actualTableName},
    );
  });

  test('every backed-up table comes back exactly', () async {
    // The v11 world holds rows in nearly every table; opening it upgrades it.
    final source = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) => raw.execute(
          File(
            'test/core/database/fixtures/financial_world_v11.sql',
          ).readAsStringSync(),
        ),
      ),
    );
    addTearDown(source.close);
    final backup = await backupOf(source);
    final target = open();
    await addPerson(target, 'old', 'Old');
    await addLoan(target, 'old-loan', 'old');

    await target.restoreBackup(backup);
    expect(await backupOf(target), backup);
  });

  test('replaces what was there, tells the screens, and leaves sync off with '
      'nothing half done', () async {
    final source = open();
    await addPerson(source, 'p1', 'Mona');
    await addLoan(source, 't1', 'p1');
    final backup = await backupOf(source);

    final target = open();
    await addPerson(target, 'p2', 'Omar');
    await target
        .into(target.syncState)
        .insert(
          SyncStateCompanion.insert(
            id: 'singleton',
            deviceId: 'd',
            lastPulledRevision: const Value(90),
            bootstrapEnqueued: const Value(true),
          ),
        );
    await target.customStatement(
      'INSERT INTO sync_outbox (op_id, entity_type, entity_id, op_type, '
      "payload_json, depends_on_rank, status, created_at) VALUES ('o', "
      "'person', 'p2', 'upsert', '{}', 0, 'pending', 1)",
    );
    final names = StreamRecorder(
      target.select(target.people).map((p) => p.name).watch(),
    );
    addTearDown(names.cancel);
    await names.waitFor((n) => n.contains('Omar'));

    expect(await target.restoreBackup(backup), 2);
    await names.waitFor((n) => n.length == 1 && n.single == 'Mona');
    expect(
      (await target.select(target.moneyTransactions).getSingle())
          .amountMinorUnits,
      9007199254740993,
    );
    expect(await target.select(target.syncOutboxEntries).get(), isEmpty);
    final sync = await target.select(target.syncState).getSingle();
    expect(sync.enabled, isFalse);
    expect(sync.lastPulledRevision, 0);
    expect(sync.bootstrapEnqueued, isFalse);
    expect(sync.deviceId, 'd');
  });

  test(
    'a backup from an older app reads its missing columns as empty',
    () async {
      final source = open();
      await addPerson(source, 'p1', 'Mona');
      await addLoan(source, 't1', 'p1');
      final backup = await backupOf(source);
      final tables = backup['tables']! as Map<String, Object?>;
      tables.remove('recurring_entries');
      ((tables['money_transactions']! as List).single as Map).remove(
        'due_date',
      );
      backup['schema'] = 13;

      final target = open();
      await target.restoreBackup(backup);
      expect(
        (await target.select(target.moneyTransactions).getSingle()).dueDate,
        isNull,
      );
    },
  );

  test('a newer or malformed backup changes nothing', () async {
    final target = open();
    await addPerson(target, 'p2', 'Omar');
    final good = await backupOf(target);
    final before = await backupOf(target);
    final bad = <Map<String, Object?>>[
      {...good, 'schema': target.schemaVersion + 1},
      {...good, 'format': 2},
      {'format': 1, 'schema': 16},
      {
        ...good,
        'tables': {
          'people': [
            {'nonsense': 1},
          ],
        },
      },
    ];
    for (final backup in bad) {
      await expectLater(target.restoreBackup(backup), throwsFormatException);
      expect(await backupOf(target), before);
    }
  });
}
