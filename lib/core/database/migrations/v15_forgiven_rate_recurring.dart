import '../app_database.dart';
import 'migration_guards.dart';

/// The v14 -> v15 step (024): nullable `is_forgiven` on
/// `money_transactions`, nullable `rate_micros` and `rate_currency_code` on
/// `finance_entries`, and the local-only `recurring_entries` table. No
/// default, no backfill and no index.
///
/// Guarded, so a file that got past this step without advancing its version
/// also re-opens. After release this file is frozen: fix forward in v16.
Future<void> migrateToForgivenRateRecurring(AppDatabase db, Migrator m) async {
  await ensureColumn(
    db,
    m,
    db.moneyTransactions,
    db.moneyTransactions.isForgiven,
  );
  await ensureColumn(db, m, db.financeEntries, db.financeEntries.rateMicros);
  await ensureColumn(
    db,
    m,
    db.financeEntries,
    db.financeEntries.rateCurrencyCode,
  );
  await ensureTable(db, m, db.recurringEntries);
}
