import 'package:daftary/core/database/app_database.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support/v11_fixture.dart';

/// 024: the v13 -> v14 step adds nullable `due_date` to
/// `money_transactions` and changes no existing row.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  AppDatabase over(Database raw) => AppDatabase.forTesting(
    NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
  );

  Future<Database> createV13() async {
    final raw = sqlite3.openInMemory();
    final bootstrap = over(raw);
    await bootstrap.customSelect('SELECT 1').get();
    await bootstrap.close();
    dropDueDateAddition(raw);
    raw
      ..execute('PRAGMA user_version = 13;')
      ..execute(
        'INSERT INTO people (id, name, normalized_name, created_at, '
        "updated_at) VALUES ('p1', 'Mona', 'mona', 1, 1)",
      )
      ..execute(
        'INSERT INTO money_transactions (id, idempotency_key, person_id, '
        'amount_minor_units, currency_code, direction, kind, date, note, '
        "created_at, import_source) VALUES ('t1', 'k-t1', 'p1', 150000, "
        "'EGP', 'given', 'initialExchange', 1760000000000, 'lunch', 1, 'sms')",
      );
    return raw;
  }

  for (final rerun in [false, true]) {
    test('v13 -> v14 keeps every row and reads no due date '
        '(step already ran: $rerun)', () async {
      final raw = await createV13();
      addTearDown(raw.close);
      final before = {...raw.select('SELECT * FROM money_transactions').single};
      expect(before.containsKey('due_date'), isFalse);
      if (rerun) {
        final first = over(raw);
        await first.customSelect('SELECT 1').get();
        await first.close();
        raw.execute('PRAGMA user_version = 13;');
      }

      final db = over(raw);
      addTearDown(db.close);
      final row = await db.select(db.moneyTransactions).getSingle();

      expect(raw.select('PRAGMA user_version').single.values.single, 16);
      expect(row.dueDate, isNull);
      expect(
        {...raw.select('SELECT * FROM money_transactions').single},
        {...before, 'due_date': null, 'is_forgiven': null},
      );
    });
  }
}
