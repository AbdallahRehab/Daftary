import 'package:daftary/core/database/app_database.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support/v11_fixture.dart';

/// 024: the v14 -> v15 step adds three nullable columns and the empty
/// `recurring_entries` table, and changes no existing row.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  AppDatabase over(Database raw) => AppDatabase.forTesting(
    NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
  );

  for (final rerun in [false, true]) {
    test('v14 -> v15 keeps every row (step already ran: $rerun)', () async {
      final raw = sqlite3.openInMemory();
      addTearDown(raw.close);
      final bootstrap = over(raw);
      await bootstrap.customSelect('SELECT 1').get();
      await bootstrap.close();
      dropForgivenRateRecurringAdditions(raw);
      raw
        ..execute('PRAGMA user_version = 14;')
        ..execute(
          'INSERT INTO people (id, name, normalized_name, created_at, '
          "updated_at) VALUES ('p1', 'Mona', 'mona', 1, 1)",
        )
        ..execute(
          'INSERT INTO money_transactions (id, idempotency_key, person_id, '
          'amount_minor_units, currency_code, direction, kind, date, '
          "created_at) VALUES ('t1', 'k1', 'p1', 5000, 'EGP', 'received', "
          "'repayment', 1760000000000, 1)",
        );
      final before = {...raw.select('SELECT * FROM money_transactions').single};
      if (rerun) {
        final first = over(raw);
        await first.customSelect('SELECT 1').get();
        await first.close();
        raw.execute('PRAGMA user_version = 14;');
      }

      final db = over(raw);
      addTearDown(db.close);
      expect(await db.select(db.recurringEntries).get(), isEmpty);
      // v16, in the same open.
      expect(await db.select(db.gameyas).get(), isEmpty);
      expect(await db.select(db.gameyaPayments).get(), isEmpty);
      expect(raw.select('PRAGMA user_version').single.values.single, 16);
      expect(
        {...raw.select('SELECT * FROM money_transactions').single},
        {...before, 'is_forgiven': null},
      );
      for (final (table, column) in v15Columns) {
        expect(
          raw.select('PRAGMA table_info("$table")').map((c) => c['name']),
          contains(column),
        );
      }
    });
  }
}
