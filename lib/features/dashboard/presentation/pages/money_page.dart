import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/feature_flags.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../budgets/domain/entities/budget_month.dart';
import '../../../finance/domain/entities/recurring_entry.dart';
import '../../../finance/domain/repositories/recurring_entries_repository.dart';
import '../../../finance/presentation/pages/recurring_entries_page.dart';
import '../../../gameya/presentation/pages/gameya_list_page.dart';
import '../../../savings/presentation/savings_routes.dart';
import '../../../sms_import/presentation/routes.dart';

/// The Money tab (024): the way into everything about the user's own money,
/// as opposed to the balances with other people on the People tab. Links,
/// and a card for the recurring entries due today or earlier.
class MoneyPage extends StatelessWidget {
  const MoneyPage({super.key});

  static const String location = '/money';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sections = <(IconData, String, String, String)>[
      (
        Icons.receipt_long_outlined,
        l10n.financeTitle,
        l10n.moneyFinanceSubtitle,
        '/finance',
      ),
      (
        Icons.insights_outlined,
        l10n.reportsTitle,
        l10n.moneyReportsSubtitle,
        '/finance/reports',
      ),
      (
        Icons.event_repeat_outlined,
        l10n.recurringTitle,
        l10n.recurringSubtitle,
        RecurringEntriesPage.location,
      ),
      (
        Icons.groups_outlined,
        l10n.gameyaTitle,
        l10n.gameyaSubtitle,
        GameyaListPage.location,
      ),
      (
        Icons.account_balance_wallet_outlined,
        l10n.budgetsTitle,
        l10n.budgetsOverviewEntrySubtitle,
        // Always the current month, which offers to create a budget when
        // there is none (010 FR-018).
        '/budgets/${BudgetMonth.current()}',
      ),
      (
        Icons.savings_outlined,
        l10n.homeSavingsTitle,
        l10n.homeSavingsEntrySubtitle,
        SavingsRoutes.overview,
      ),
      if (kBankMessageImportFeatureEnabled)
        (
          Icons.sms_outlined,
          l10n.smsImportSettingsTitle,
          l10n.smsImportSettingsEntrySubtitle,
          BankMessagesRoutes.hub,
        ),
      // Opens the chat, which shows a disabled state linking to settings
      // until the assistant is set up (014 FR-001).
      (
        Icons.auto_awesome_outlined,
        l10n.aiAssistantTitle,
        l10n.aiAssistantHomeEntrySubtitle,
        '/ai-assistant/chat',
      ),
    ];
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.moneyTabTitle)),
      body: ListView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        children: [
          const _DueRecurringCard(),
          for (final (icon, title, subtitle, target) in sections)
            Card(
              child: ListTile(
                leading: Icon(icon),
                title: Text(title),
                subtitle: Text(subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(target),
              ),
            ),
        ],
      ),
    );
  }
}

/// Says how many recurring entries are waiting to be recorded; takes no
/// space when there are none.
class _DueRecurringCard extends StatefulWidget {
  const _DueRecurringCard();

  @override
  State<_DueRecurringCard> createState() => _DueRecurringCardState();
}

class _DueRecurringCardState extends State<_DueRecurringCard> {
  final Stream<List<RecurringEntry>> _entries =
      getIt<RecurringEntriesRepository>().watchAll();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _entries,
    builder: (context, snapshot) {
      final today = DateTime.now();
      final due = [...?snapshot.data].where((e) => e.isDueOn(today)).length;
      if (due == 0) return const SizedBox.shrink();
      final colors = Theme.of(context).colorScheme;
      return Card(
        color: colors.secondaryContainer,
        child: ListTile(
          textColor: colors.onSecondaryContainer,
          iconColor: colors.onSecondaryContainer,
          leading: const Icon(Icons.notifications_active_outlined),
          title: Text(AppLocalizations.of(context)!.recurringDueCount(due)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(RecurringEntriesPage.location),
        ),
      );
    },
  );
}
