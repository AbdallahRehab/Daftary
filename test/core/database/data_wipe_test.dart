import 'package:daftary/core/database/app_database.dart';
import 'package:daftary/core/database/data_wipe.dart';
import 'package:daftary/core/database/finance_category_seed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// T031 — `AppDatabase.deleteAllUserData()` against a real in-memory drift
/// database (research.md Decision 10). Atomicity is a property of the SQL
/// transaction boundary, not of the Dart call sequence, so the failure cases
/// below are forced *inside SQLite* (a `RAISE(ABORT)` trigger) partway
/// through the wipe, and the assertions read the tables back afterwards.
void main() {
  late AppDatabase db;

  // One test deliberately opens a second, independent in-memory database to
  // compare against; the two never share an executor.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    // Enforce foreign keys for the whole test so the wipe's delete order is
    // proven FK-safe, not merely tolerated by SQLite's lax default.
    await db.customStatement('PRAGMA foreign_keys = ON');
  });

  tearDown(() => db.close());

  Future<int> countRows(TableInfo<Table, dynamic> table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS c FROM ${table.actualTableName}')
        .getSingle();
    return row.read<int>('c');
  }

  Future<Map<String, int>> snapshotCounts() async => {
    for (final table in db.allTables)
      table.actualTableName: await countRows(table),
  };

  /// Full row contents of every table, so "intact" means byte-for-byte
  /// identical, not merely the same number of rows.
  Future<Map<String, List<Map<String, Object?>>>> snapshotContents() async => {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final row
            in await db
                .customSelect(
                  'SELECT * FROM ${table.actualTableName} ORDER BY rowid',
                )
                .get())
          row.data,
      ],
  };

  /// Puts at least one row in every table of [AppDatabase], with every
  /// foreign key pointing at a real parent row.
  Future<void> populateEveryTable() async {
    const t = 1760000000000;
    await db
        .into(db.people)
        .insert(
          PeopleCompanion.insert(
            id: 'p1',
            name: 'Ahmed',
            normalizedName: 'ahmed',
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.occasions)
        .insert(
          OccasionsCompanion.insert(
            id: 'o1',
            idempotencyKey: 'ok1',
            name: 'Wedding',
            date: t,
            type: 'wedding',
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.occasionAttachments)
        .insert(
          OccasionAttachmentsCompanion.insert(
            id: 'a1',
            occasionId: 'o1',
            filePath: '/nonexistent/a1.jpg',
            createdAt: t,
          ),
        );
    await db
        .into(db.ocrScans)
        .insert(
          OcrScansCompanion.insert(
            id: 's1',
            idempotencyKey: 'sk1',
            sourceImagePath: '/nonexistent/s1.jpg',
            status: 'needsReview',
            occasionId: const Value('o1'),
            createdAt: t,
          ),
        );
    await db
        .into(db.candidateEntries)
        .insert(
          CandidateEntriesCompanion.insert(
            id: 'c1',
            scanId: 's1',
            personName: 'Ahmed',
            personNameConfidenceKind: 'read',
            personNameConfidenceLevel: 'high',
            matchedPersonId: const Value('p1'),
            amountConfidenceKind: 'read',
            amountConfidenceLevel: 'high',
            directionConfidenceKind: 'inferred',
            directionConfidenceLevel: 'low',
            dateConfidenceKind: 'read',
            dateConfidenceLevel: 'none',
            rawOcrText: 'Ahmed 100',
            createdAt: t,
          ),
        );
    await db
        .into(db.moneyTransactions)
        .insert(
          MoneyTransactionsCompanion.insert(
            id: 'm1',
            idempotencyKey: 'mk1',
            personId: 'p1',
            amountMinorUnits: 10000,
            direction: 'given',
            kind: 'occasionContribution',
            date: t,
            occasionId: const Value('o1'),
            createdAt: t,
          ),
        );
    await db
        .into(db.transactionAuditEntries)
        .insert(
          TransactionAuditEntriesCompanion.insert(
            id: 'au1',
            transactionId: 'm1',
            changeType: 'created',
            changedAt: t,
          ),
        );
    // The seeded starter categories already exist (`beforeOpen`); add a
    // custom one too so the post-wipe state is distinguishable from "the
    // wipe skipped this table".
    await db
        .into(db.financeCategories)
        .insert(
          FinanceCategoriesCompanion.insert(
            id: 'custom1',
            name: 'Pets',
            normalizedName: 'pets',
            type: 'expense',
            icon: 'other',
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.financeEntries)
        .insert(
          FinanceEntriesCompanion.insert(
            id: 'f1',
            idempotencyKey: 'fk1',
            categoryId: 'custom1',
            type: 'expense',
            amountMinorUnits: 5000,
            date: t,
            createdAt: t,
          ),
        );
    await db
        .into(db.financeEntryAudits)
        .insert(
          FinanceEntryAuditsCompanion.insert(
            id: 'fa1',
            financeEntryId: 'f1',
            changeType: 'created',
            changedAt: t,
          ),
        );
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            id: 'b1',
            idempotencyKey: 'bk1',
            month: '2026-09',
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.budgetCategoryAllocations)
        .insert(
          BudgetCategoryAllocationsCompanion.insert(
            id: 'ba1',
            idempotencyKey: 'bak1',
            budgetId: 'b1',
            categoryId: 'custom1',
            plannedAmountMinorUnits: 20000,
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.savingsGoals)
        .insert(
          SavingsGoalsCompanion.insert(
            id: 'g1',
            idempotencyKey: 'gk1',
            name: 'Emergency Fund',
            targetAmountMinorUnits: 10000000,
            createdAt: t,
            updatedAt: t,
          ),
        );
    await db
        .into(db.savingsContributions)
        .insert(
          SavingsContributionsCompanion.insert(
            id: 'sc1',
            idempotencyKey: 'sck1',
            goalId: 'g1',
            type: 'contribution',
            amountMinorUnits: 3500000,
            enteredAmountMinorUnits: 3500000,
            enteredCurrencyCode: 'EGP',
            date: t,
            createdAt: t,
          ),
        );
    await db
        .into(db.savingsContributionAudits)
        .insert(
          SavingsContributionAuditsCompanion.insert(
            id: 'sa1',
            contributionId: 'sc1',
            changeType: 'edited',
            previousValuesJson: '{"amountMinorUnits":3000000}',
            changedAt: t,
          ),
        );
    await db
        .into(db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            id: 'singleton',
            languageCode: 'ar',
            updatedAt: t,
          ),
        );
    await db
        .into(db.onboardingStatus)
        .insert(
          OnboardingStatusCompanion.insert(
            id: 'singleton',
            isComplete: const Value(true),
          ),
        );
    await db
        .into(db.aiConversations)
        .insert(
          AiConversationsCompanion.insert(
            id: 'conv1',
            createdAt: t,
            lastActivityAt: t,
          ),
        );
    await db
        .into(db.aiMessages)
        .insert(
          AiMessagesCompanion.insert(
            id: 'msg1',
            conversationId: 'conv1',
            sender: 'user',
            content: 'How much did I spend on food?',
            status: 'sent',
            createdAt: t,
          ),
        );
    await db
        .into(db.aiSettings)
        .insert(
          AiSettingsCompanion.insert(
            id: 'singleton',
            providerId: const Value('custom'),
            updatedAt: t,
          ),
        );
    // 017 / 018 / 021 — the tables `main` added before the 008-015 merge.
    await db.customStatement(
      "INSERT INTO notification_preferences (id) VALUES ('singleton')",
    );
    await db.customStatement(
      'INSERT INTO notification_history (id, source_type, source_id, '
      "last_notified_band, last_notified_at) VALUES ('n1', 'budgetCategory', "
      "'b1', 'nearFull', $t)",
    );
    await db.customStatement(
      'INSERT INTO primary_currency_settings (id, updated_at) '
      "VALUES ('singleton', $t)",
    );
    await db.customStatement(
      'INSERT INTO exchange_rates (id, currency_code, '
      'relative_to_currency_code, rate_micros, last_updated_at) '
      "VALUES ('rate_USD_EGP', 'USD', 'EGP', 48500000, $t)",
    );
    await db.customStatement(
      'INSERT INTO recurring_entries (id, type, category_id, '
      'amount_minor_units, currency_code, repeats, anchor_day, next_date, '
      "created_at) VALUES ('re1', 'expense', 'c1', 300000, 'EGP', "
      "'monthly', 1, $t, $t)",
    );
    await db.customStatement(
      'INSERT INTO gameyas (id, name, amount_minor_units, currency_code, '
      "members, my_turn, repeats, start_date, created_at) VALUES ('g1', "
      "'Work', 100000, 'EGP', 10, 3, 'monthly', $t, $t)",
    );
    await db.customStatement(
      'INSERT INTO gameya_payments (gameya_id, turn, paid_at) '
      "VALUES ('g1', 1, $t)",
    );
    await db.customStatement(
      'INSERT INTO sync_outbox (op_id, entity_type, entity_id, op_type, '
      'payload_json, depends_on_rank, status, created_at) '
      "VALUES ('op1', 'person', 'p1', 'upsert', '{}', 0, 'pending', $t)",
    );
    await db.customStatement(
      'INSERT INTO sync_record_meta (entity_type, entity_id, state) '
      "VALUES ('person', 'p1', 'dirty')",
    );
    await db.customStatement(
      'INSERT INTO sync_conflicts (id, entity_type, entity_id, '
      'local_payload_json, server_payload_json, server_revision, '
      "detected_at) VALUES ('c1', 'person', 'p1', '{}', '{}', 1, $t)",
    );
    await db.customStatement(
      'INSERT INTO conflict_resolutions (id, entity_type, entity_id, '
      'chosen_side, discarded_values_json, resolved_at) '
      "VALUES ('r1', 'person', 'p1', 'local', '{}', $t)",
    );
    await db.customStatement(
      "INSERT INTO sync_state (id, device_id) VALUES ('singleton', 'd1')",
    );
    // 023 Bank SMS Import: the five local-only tables (no FKs). The parent
    // pending row goes first so the fee item's link points at a real row.
    await db
        .into(db.pendingSmsImports)
        .insert(
          PendingSmsImportsCompanion.insert(
            id: 'imp1',
            fingerprint: 'fp-1',
            origin: 'scan',
            bankId: 'nbe',
            parserId: 'nbe',
            ruleVersion: 'nbe@1',
            kind: 'card_purchase',
            direction: 'debit',
            confidenceJson: '{}',
            createdAt: t,
            expiresAt: t + 30 * 86400000,
            amountMinorUnits: const Value(150000),
            currencyCode: const Value('EGP'),
            rawBlob: Value(Uint8List.fromList([1, 2, 3])),
          ),
        );
    await db
        .into(db.pendingSmsImports)
        .insert(
          PendingSmsImportsCompanion.insert(
            id: 'imp1-fee',
            fingerprint: 'fp-1-fee',
            parentImportId: const Value('imp1'),
            origin: 'scan',
            bankId: 'nbe',
            parserId: 'nbe',
            ruleVersion: 'nbe@1',
            kind: 'fee',
            direction: 'debit',
            confidenceJson: '{}',
            createdAt: t,
            expiresAt: t + 30 * 86400000,
          ),
        );
    await db
        .into(db.smsImportTombstones)
        .insert(
          SmsImportTombstonesCompanion.insert(
            fingerprint: 'fp-old',
            outcome: 'added',
            bankId: 'nbe',
            savedRecordId: const Value('t1'),
            savedRecordType: const Value('moneyTransaction'),
            createdAt: t,
            purgeAfter: t + 97 * 86400000,
          ),
        );
    await db
        .into(db.smsSenderMutes)
        .insert(SmsSenderMutesCompanion.insert(senderId: 'NBE', createdAt: t));
    await db
        .into(db.smsMerchantCategoryMappings)
        .insert(
          SmsMerchantCategoryMappingsCompanion.insert(
            merchantKey: 'carrefour',
            entryType: 'expense',
            categoryId: 'seed_food',
            updatedAt: t,
          ),
        );
    await db
        .into(db.smsImportSettings)
        .insert(
          SmsImportSettingsCompanion.insert(
            id: 'singleton',
            isEnabled: const Value(true),
            scannedCount: const Value(5),
          ),
        );
  }

  test('fixture populates every table in AppDatabase', () async {
    await populateEveryTable();
    final counts = await snapshotCounts();
    // Guards the rest of this file: if a future feature adds a table, this
    // fails until the fixture (and so the wipe assertions) covers it.
    for (final entry in counts.entries) {
      expect(entry.value, greaterThan(0), reason: '${entry.key} is empty');
    }
  });

  test('empties every table, leaving only the fresh-install starter '
      'categories', () async {
    await populateEveryTable();

    await db.deleteAllUserData();

    for (final table in db.allTables) {
      if (table.actualTableName == db.financeCategories.actualTableName) {
        continue;
      }
      expect(
        await countRows(table),
        0,
        reason: '${table.actualTableName} still has rows',
      );
    }

    final categories = await db.select(db.financeCategories).get();
    expect(categories.map((c) => c.id).toSet(), {
      for (final seed in defaultFinanceCategorySeeds) 'seed_${seed.key}',
    });
    expect(categories.every((c) => c.isDefault && !c.isArchived), isTrue);
  });

  test('empties every bank SMS import table (023 SC-011), and the '
      'import_source values go with their rows', () async {
    await populateEveryTable();
    await db.customStatement(
      "UPDATE money_transactions SET import_source = 'sms'",
    );
    await db.customStatement(
      "UPDATE finance_entries SET import_source = 'sms'",
    );

    await db.deleteAllUserData();

    for (final table in <TableInfo<Table, dynamic>>[
      db.pendingSmsImports,
      db.smsImportTombstones,
      db.smsSenderMutes,
      db.smsMerchantCategoryMappings,
      db.smsImportSettings,
    ]) {
      expect(
        await countRows(table),
        0,
        reason: '${table.actualTableName} still has rows',
      );
    }
    final imported = await db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM money_transactions WHERE '
          'import_source IS NOT NULL) + (SELECT COUNT(*) FROM '
          'finance_entries WHERE import_source IS NOT NULL) AS c',
        )
        .getSingle();
    expect(imported.read<int>('c'), 0);
  });

  test('post-wipe state equals a freshly created database', () async {
    final fresh = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(fresh.close);
    Future<Map<String, int>> countsOf(AppDatabase d) async => {
      for (final table in d.allTables)
        table.actualTableName:
            (await d
                    .customSelect(
                      'SELECT COUNT(*) AS c FROM ${table.actualTableName}',
                    )
                    .getSingle())
                .read<int>('c'),
    };

    await populateEveryTable();
    await db.deleteAllUserData();

    expect(await countsOf(db), await countsOf(fresh));
  });

  test('is idempotent: a second call on an already-wiped database is a '
      'safe no-op', () async {
    await populateEveryTable();
    await db.deleteAllUserData();
    final afterFirst = await snapshotCounts();

    await db.deleteAllUserData();

    // Counts, not contents: the re-seeded starter rows legitimately carry
    // a new `created_at` each time.
    expect(await snapshotCounts(), afterFirst);
  });

  test('a failure partway through the wipe rolls back every earlier delete '
      '(FR-018)', () async {
    await populateEveryTable();
    final before = await snapshotContents();

    // Several tables (audit entries, transactions, people, occasions,
    // budgets …) are deleted before finance_entries, so by the time this
    // fires the transaction has already emptied most of the database.
    await db.customStatement('''
      CREATE TRIGGER force_wipe_failure BEFORE DELETE ON finance_entries
      BEGIN SELECT RAISE(ABORT, 'forced mid-wipe failure'); END;
    ''');

    await expectLater(db.deleteAllUserData(), throwsA(anything));

    expect(await snapshotContents(), before);
  });

  test('a failure while re-seeding, after every delete has run, still '
      'rolls the whole wipe back', () async {
    await populateEveryTable();
    final before = await snapshotContents();

    await db.customStatement('''
      CREATE TRIGGER force_seed_failure BEFORE INSERT ON finance_categories
      BEGIN SELECT RAISE(ABORT, 'forced re-seed failure'); END;
    ''');

    await expectLater(db.deleteAllUserData(), throwsA(anything));

    expect(await snapshotContents(), before);
  });

  test('userFilePaths lists every stored attachment and scan image', () async {
    await populateEveryTable();

    expect(await db.userFilePaths(), {
      '/nonexistent/a1.jpg',
      '/nonexistent/s1.jpg',
    });
  });
}
