import '../app_database.dart';
import 'migration_guards.dart';

/// The v13 -> v14 step (024): nullable `due_date` on `money_transactions`,
/// with no default, no backfill and no index, so every existing row reads
/// `NULL` ("no date agreed").
///
/// Guarded, so a file that got past this step without advancing its version
/// also re-opens. After release this file is frozen: fix forward in v15.
Future<void> migrateToDueDate(AppDatabase db, Migrator m) => ensureColumn(
  db,
  m,
  db.moneyTransactions,
  db.moneyTransactions.dueDate,
);
