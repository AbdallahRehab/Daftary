import 'app_database.dart';

/// The content of a backup file (024): every record the user typed in, as
/// plain rows. An extension on [AppDatabase] like `DataWipe`, since no
/// single feature owns every table.
///
/// Not in a backup: photos and scanned pages, bank messages, the assistant,
/// and this phone's own settings and sync state.
extension DataBackup on AppDatabase {
  static const int formatVersion = 1;

  /// Parents before children. A table that holds the user's records MUST be
  /// here; `test/core/database/data_backup_test.dart` fails for one that is
  /// neither here nor in [localOnlyBackupExclusions].
  List<TableInfo<Table, Object?>> get backupTables => [
    people,
    occasions,
    moneyTransactions,
    transactionAuditEntries,
    financeCategories,
    financeEntries,
    financeEntryAudits,
    recurringEntries,
    gameyas,
    gameyaPayments,
    budgets,
    budgetCategoryAllocations,
    savingsGoals,
    savingsContributions,
    savingsContributionAudits,
    primaryCurrencySettings,
    exchangeRates,
  ];

  /// The JSON-ready content of a backup, read in one transaction.
  Future<Map<String, Object?>> readBackup() => transaction(
    () async => {
      'format': formatVersion,
      'schema': schemaVersion,
      'tables': {
        for (final table in backupTables)
          table.actualTableName: [
            for (final row in await customSelect(
              'SELECT * FROM "${table.actualTableName}"',
            ).get())
              row.data,
          ],
      },
    },
  );

  /// Replaces every record in [backupTables] with [backup], in one
  /// transaction: on any error nothing changes. Returns how many people,
  /// transactions and entries came back.
  ///
  /// Cloud sync is left switched off with everything queued again, so the
  /// cloud copy is compared with the restored records, never silently put
  /// over them, once the user switches it back on.
  ///
  /// Throws a [FormatException] for a backup this app cannot read.
  Future<int> restoreBackup(Map<String, Object?> backup) async {
    final schema = backup['schema'];
    final tables = backup['tables'];
    if (backup['format'] != formatVersion ||
        schema is! int ||
        schema > schemaVersion ||
        tables is! Map<String, Object?>) {
      throw const FormatException('Unknown backup format');
    }
    final restored = await transaction(() async {
      await customStatement('PRAGMA defer_foreign_keys = ON');
      for (final table in backupTables.reversed) {
        await delete(table).go();
      }
      var records = 0;
      for (final table in backupTables) {
        // A table added after the backup was made is simply empty.
        final rows = tables[table.actualTableName] ?? const <Object?>[];
        if (rows is! List<Object?>) {
          throw const FormatException('Unknown backup format');
        }
        for (final row in rows) {
          if (row is! Map<String, Object?>) {
            throw const FormatException('Unknown backup format');
          }
          await _insertRow(table, row);
        }
        if (table == people ||
            table == moneyTransactions ||
            table == financeEntries) {
          records += rows.length;
        }
      }
      // A photo stays with its occasion, if that occasion came back.
      await customStatement(
        'DELETE FROM occasion_attachments '
        'WHERE occasion_id NOT IN (SELECT id FROM occasions)',
      );
      await delete(syncOutboxEntries).go();
      await delete(syncRecordMeta).go();
      await delete(syncConflicts).go();
      await update(syncState).write(
        const SyncStateCompanion(
          enabled: Value(false),
          lastPulledRevision: Value(0),
          bootstrapEnqueued: Value(false),
          initialUploadDone: Value(false),
        ),
      );
      await requeueForSync();
      return records;
    });
    markTablesUpdated(allTables);
    return restored;
  }

  /// Only columns this schema has are written, so the names in a file never
  /// reach the SQL.
  Future<void> _insertRow(
    TableInfo<Table, Object?> table,
    Map<String, Object?> row,
  ) async {
    final columns = [
      for (final column in table.$columns)
        if (row.containsKey(column.name)) column.name,
    ];
    if (columns.isEmpty) throw const FormatException('Empty backup row');
    await customStatement(
      'INSERT INTO "${table.actualTableName}" '
      '(${columns.map((c) => '"$c"').join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final column in columns) row[column]],
    );
  }
}

/// The tables deliberately left out of a backup.
const Set<String> localOnlyBackupExclusions = {
  'app_settings',
  'onboarding_status',
  'notification_preferences',
  'notification_history',
  'occasion_attachments',
  'ocr_scans',
  'candidate_entries',
  'ai_conversations',
  'ai_messages',
  'ai_settings',
  'sync_outbox',
  'sync_record_meta',
  'sync_conflicts',
  'conflict_resolutions',
  'sync_state',
  'pending_sms_imports',
  'sms_import_tombstones',
  'sms_sender_mutes',
  'sms_merchant_category_mappings',
  'sms_import_settings',
};
