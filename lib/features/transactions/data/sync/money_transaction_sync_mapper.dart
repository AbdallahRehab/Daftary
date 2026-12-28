import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/sync/sync_entity_type.dart';
import '../../../../core/sync/sync_mapper_registry.dart';

/// 021: `money_transactions` ⇄ the `money_transaction` wire payload
/// (contracts/sync-rpc.md §1). A soft delete travels as `deleted_at`.
@lazySingleton
class MoneyTransactionSyncMapper extends SyncMapper<MoneyTransaction> {
  const MoneyTransactionSyncMapper();

  static const directions = {'given', 'received'};
  static const kinds = {'initialExchange', 'repayment', 'occasionContribution'};
  static const sources = {'manual', 'ocr'};

  @override
  SyncEntityType get type => SyncEntityType.moneyTransaction;

  @override
  Map<String, Object?> toWire(MoneyTransaction row) => {
    'id': row.id,
    'idempotency_key': row.idempotencyKey,
    'person_id': row.personId,
    'amount_minor': SyncWire.money(row.amountMinorUnits),
    'currency_code': row.currencyCode,
    'direction': row.direction,
    'kind': row.kind,
    ...SyncWire.occurrence(row.date),
    'note': row.note,
    // 022: 008's occasion link and 009's provenance. `ocr_scan_id` points at
    // a scan that stays on this device — a plain label elsewhere.
    'occasion_id': row.occasionId,
    'counts_toward_balance': row.countsTowardBalance,
    'source': row.source,
    'ocr_scan_id': row.ocrScanId,
    'edited_at': SyncWire.instantOrNull(row.editedAt),
    'deleted_at': SyncWire.instantOrNull(row.deletedAt),
    'client_created_at': SyncWire.instant(row.createdAt),
    'client_updated_at': SyncWire.instant(
      SyncWire.latest([row.createdAt, row.editedAt, row.deletedAt]),
    ),
    // 023 (027): provenance travels only when set, so a pre-023 row keeps
    // its exact v1.0.1 wire shape and a null never travels over a value.
    if (row.importSource != null) 'import_source': row.importSource,
    // 024 (029): set once, when the row is recorded, and never changed.
    if (row.isForgiven != null) 'is_forgiven': row.isForgiven,
    // 024 (028): the due date is a calendar day. A never-edited row without
    // one keeps its earlier wire shape; an edited row always sends the key,
    // so clearing the date travels too.
    if (row.dueDate != null || row.editedAt != null)
      'due_on': row.dueDate == null
          ? null
          : SyncWire.localDay(
              DateTime.fromMillisecondsSinceEpoch(row.dueDate!),
            ),
  };

  @override
  MoneyTransactionsCompanion fromWire(
    Map<String, Object?> json, {
    MoneyTransaction? existingLocal,
  }) => MoneyTransactionsCompanion.insert(
    id: SyncWire.string(json, 'id'),
    idempotencyKey: SyncWire.string(json, 'idempotency_key'),
    personId: SyncWire.string(json, 'person_id'),
    amountMinorUnits: SyncWire.parseMoney(json['amount_minor'], 'amount_minor'),
    currencyCode: Value(SyncWire.string(json, 'currency_code')),
    direction: SyncWire.oneOf(json, 'direction', directions),
    kind: SyncWire.oneOf(json, 'kind', kinds),
    date: SyncWire.parseLocalDay(json),
    note: Value(SyncWire.stringOrNull(json, 'note')),
    occasionId: Value(SyncWire.stringOrNull(json, 'occasion_id')),
    // A row the server stored before 022 has none of these: it was an
    // ordinary, counting, hand-typed transaction.
    countsTowardBalance: Value(
      json['counts_toward_balance'] == null
          ? true
          : SyncWire.boolean(json, 'counts_toward_balance'),
    ),
    source: Value(
      json['source'] == null
          ? 'manual'
          : SyncWire.oneOf(json, 'source', sources),
    ),
    ocrScanId: Value(SyncWire.stringOrNull(json, 'ocr_scan_id')),
    createdAt: SyncWire.parseFirstInstant(json, const [
      'client_created_at',
      'server_created_at',
    ]),
    editedAt: Value(
      SyncWire.parseInstantOrNull(json['edited_at'], 'edited_at'),
    ),
    deletedAt: Value(
      SyncWire.parseInstantOrNull(json['deleted_at'], 'deleted_at'),
    ),
    // 023 (027): an absent key (server before 027) or a null (a pre-027
    // row, or `keepTheirs` on one) never downgrades local provenance.
    importSource: Value(
      SyncWire.stringOrNull(json, 'import_source') ??
          existingLocal?.importSource,
    ),
    // 024 (029): never downgraded by a server or a row without it.
    isForgiven: Value(
      (json['is_forgiven'] as bool?) ?? existingLocal?.isForgiven,
    ),
    // 024 (028): a server before 028 sends no key, which must not clear the
    // date on this device; a null is a cleared date.
    dueDate: Value(
      !json.containsKey('due_on')
          ? existingLocal?.dueDate
          : json['due_on'] == null
          ? null
          : SyncWire.parseLocalDay(json, dayField: 'due_on'),
    ),
  );
}
