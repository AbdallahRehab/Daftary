import 'package:material_ui/material_ui.dart';

import '../../../../core/date/app_date_formatter.dart';
import '../../../../core/design_system/app_row_menu.dart';
import '../../../../core/design_system/change_history/app_edited_marker.dart';
import '../../../../core/design_system/currency_indicator_chip.dart';
import '../../../../core/design_system/imported_from_sms_label.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../../../core/money/money.dart';
import '../../domain/entities/money_transaction.dart';
import '../../domain/services/running_balance.dart';

/// One row in a person's transaction history: type, amount, direction,
/// date, note, and an "edited" marker when `editedAt != null` (FR-010,
/// FR-015). A repayment renders visibly distinct from a regular exchange
/// (User Story 3, Acceptance Scenario 1), and an occasion contribution
/// distinct from both, carrying the occasion's name (008 US2 AC4).
///
/// 018: the amount always renders in the record's own currency (FR-010);
/// a record whose currency differs from [primaryCurrency] also gets a
/// [CurrencyIndicatorChip], so an EGP-only history looks exactly as before.
class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    required this.transaction,
    super.key,
    this.occasionName,
    this.onTap,
    this.onDelete,
    this.onEditedTap,
    this.primaryCurrency = Currency.egp,
    this.conflictBadge,
    this.balanceAfter,
  });

  final MoneyTransaction transaction;
  final Currency primaryCurrency;

  /// The person's net right after this row, in this row's currency (see
  /// `runningBalances`). Null hides the line.
  final Money? balanceAfter;

  /// 021: a sync-conflict marker, set only while the record is in conflict
  /// — null leaves the row exactly as before.
  final Widget? conflictBadge;

  /// The linked occasion's name, resolved once per screen by
  /// `PersonDetailCubit` rather than per row (008). Ignored unless the row
  /// really is a contribution, so a stale name can never mislabel an
  /// ordinary transaction.
  final String? occasionName;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  /// 022 C3: tapping the "Edited" marker opens the change history. Null
  /// leaves the marker as plain text.
  final VoidCallback? onEditedTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isGiven = transaction.direction == TransactionDirection.given;
    final isRepayment = transaction.kind == TransactionKind.repayment;
    final occasionName = this.occasionName;
    final showOccasion =
        transaction.kind == TransactionKind.occasionContribution &&
        occasionName != null &&
        occasionName.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;
    final financeColors = context.financeColors;
    final onSurfaceVariant = colorScheme.onSurfaceVariant;
    // Colored by what the row does to the balance, like the headline above
    // it: giving moves it toward "they owe you", receiving toward "you owe
    // them". A row outside the balance does neither.
    final amountColor = !countsInBalance(transaction)
        ? onSurfaceVariant
        : isGiven
        ? financeColors.positive
        : financeColors.negative;
    final locale = Localizations.localeOf(context).languageCode;
    final formatter = EgpFormatter(locale: locale);
    final dateLabel = AppDateFormatter(locale: locale).format(transaction.date);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: amountColor.withValues(alpha: 0.12),
        child: Icon(
          isGiven ? Icons.arrow_upward : Icons.arrow_downward,
          color: amountColor,
        ),
      ),
      // Wraps rather than overflowing when the direction, the repayment tag,
      // and the edited marker don't fit on one line (narrow screen, long
      // translation, or a large system font).
      title: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(isGiven ? l10n.directionGiven : l10n.directionReceived),
          if (isRepayment)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: financeColors.neutralSurface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                transaction.isForgiven
                    ? l10n.forgivenLabel
                    : l10n.repaymentLabel,
                style: AppTypography.label,
              ),
            ),
          if (showOccasion)
            Semantics(
              // The visible text is the occasion's own name, so the kind it
              // stands for is announced rather than left implicit.
              label: '${l10n.occasionContributionBadge}: $occasionName',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  occasionName,
                  style: AppTypography.label.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          if (transaction.isEdited)
            AppEditedMarker(
              label: '(${l10n.editedLabel})',
              semanticLabel: l10n.editedLabel,
              tooltip: l10n.changeHistoryTitle,
              style: AppTypography.bodyMuted.copyWith(color: onSurfaceVariant),
              onTap: onEditedTap,
            ),
          ?conflictBadge,
        ],
      ),
      subtitle: _withDetails(
        Text(
          transaction.note?.isNotEmpty == true
              ? '$dateLabel · ${transaction.note}'
              : dateLabel,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        _balanceAfterLabel(l10n, formatter),
        switch (transaction.dueDate) {
          final due? => l10n.dueDateOn(
            AppDateFormatter(locale: locale).format(due),
          ),
          null => null,
        },
      ),
      // Capped so a large amount or a large system font never squeezes the
      // direction/date out of the row; the amount scales down to fit rather
      // than truncating digits.
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.45,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (transaction.amount.currency != primaryCurrency) ...[
              CurrencyIndicatorChip(currency: transaction.amount.currency),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  formatter.formatWithSymbol(transaction.amount),
                  style: AppTypography.figure.copyWith(color: amountColor),
                ),
              ),
            ),
            if (onDelete != null)
              AppRowMenu(
                tooltip: l10n.rowMenuTooltip(
                  formatter.formatWithSymbol(transaction.amount),
                ),
                icon: Icons.delete_outline,
                label: l10n.deleteTransactionTooltip,
                onSelected: onDelete!,
              ),
          ],
        ),
      ),
    );
  }

  String? _balanceAfterLabel(AppLocalizations l10n, EgpFormatter formatter) {
    final net = balanceAfter;
    if (net == null) return null;
    final amount = formatter.formatWithSymbol(net.abs());
    if (net.isPositive) return l10n.balanceAfterTheyOweYou(amount);
    if (net.isNegative) return l10n.balanceAfterYouOweThem(amount);
    return l10n.balanceAfterSettled;
  }

  /// Adds the balance after this row, its due date (024), and (023 FR-057) the "Imported from a
  /// bank message" label for a record that came from one.
  Widget _withDetails(
    Widget subtitle,
    String? balanceAfterLabel,
    String? dueLabel,
  ) {
    final isSms = transaction.importSource?.isSms ?? false;
    if (!isSms && balanceAfterLabel == null && dueLabel == null) {
      return subtitle;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        subtitle,
        if (balanceAfterLabel != null)
          Text(balanceAfterLabel, style: AppTypography.label),
        if (dueLabel != null) Text(dueLabel, style: AppTypography.label),
        if (isSms) const ImportedFromSmsLabel(),
      ],
    );
  }
}
