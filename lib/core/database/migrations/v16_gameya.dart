import '../app_database.dart';
import 'migration_guards.dart';

/// The v15 -> v16 step (024): the local-only `gameyas` and
/// `gameya_payments` tables. Nothing else is touched.
///
/// Guarded, so a file that got past this step without advancing its version
/// also re-opens. After release this file is frozen: fix forward in v17.
Future<void> migrateToGameya(AppDatabase db, Migrator m) async {
  await ensureTable(db, m, db.gameyas);
  await ensureTable(db, m, db.gameyaPayments);
}
