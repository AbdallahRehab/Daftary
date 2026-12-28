import 'package:material_ui/material_ui.dart';

import '../../../../core/date/app_date_formatter.dart';
import '../../../../core/design_system/app_card.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../../transactions/domain/entities/upcoming_repayment.dart';

/// Home's list of loans due to be paid back (024), soonest first, with the
/// overdue ones marked in words as well as in color. Only used with a
/// non-empty [repayments].
class UpcomingRepaymentsCard extends StatelessWidget {
  const UpcomingRepaymentsCard({
    required this.repayments,
    required this.onOpenPerson,
    super.key,
  });

  /// More than this and the card stops being a glance; the rest are on each
  /// person's page.
  static const int maxRows = 5;

  final List<UpcomingRepayment> repayments;

  /// Opens the person's page.
  final ValueChanged<String> onOpenPerson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              l10n.homeRepaymentsTitle,
              style: AppTypography.title,
            ),
          ),
          for (final repayment in repayments.take(maxRows))
            _RepaymentRow(
              repayment: repayment,
              onTap: () => onOpenPerson(repayment.personId),
            ),
        ],
      ),
    );
  }
}

class _RepaymentRow extends StatelessWidget {
  const _RepaymentRow({required this.repayment, required this.onTap});

  final UpcomingRepayment repayment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final date = AppDateFormatter(locale: locale).format(repayment.dueDate);
    final overdue = repayment.isOverdueOn(DateTime.now());
    final finance = context.financeColors;
    return ListTile(
      onTap: onTap,
      title: Text(
        repayment.theyPayYou
            ? l10n.homeRepaymentTheyPay(repayment.personName)
            : l10n.homeRepaymentYouPay(repayment.personName),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        overdue ? l10n.homeRepaymentOverdue(date) : l10n.dueDateOn(date),
        style: overdue
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.4,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            EgpFormatter(locale: locale).formatWithSymbol(repayment.remaining),
            style: AppTypography.figure.copyWith(
              color: repayment.theyPayYou ? finance.positive : finance.negative,
            ),
          ),
        ),
      ),
    );
  }
}
