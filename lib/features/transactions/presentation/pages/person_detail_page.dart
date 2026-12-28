import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/app_confirm_dialog.dart';
import '../../../../core/design_system/app_empty_view.dart';
import '../../../../core/design_system/app_row_menu.dart';
import '../../../../core/design_system/glass/app_fab.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../../../core/money/money.dart';
import '../../../cloud_sync/domain/entities/sync_conflict_item.dart';
import '../../../cloud_sync/presentation/cubit/sync_conflicts_cubit.dart';
import '../../../cloud_sync/presentation/cubit/sync_conflicts_state.dart';
import '../../../cloud_sync/presentation/widgets/conflict_badge.dart';
import '../../../cloud_sync/presentation/widgets/conflict_resolution_sheet.dart';
import '../../../currency/presentation/widgets/rate_needed_banner.dart';
import '../../../people/domain/entities/person.dart';
import '../../../people/presentation/contact_links.dart';
import '../../domain/entities/money_transaction.dart';
import '../../domain/entities/person_balance.dart';
import '../../domain/services/running_balance.dart';
import '../cubit/person_detail_cubit.dart';
import '../cubit/person_detail_state.dart';
import '../person_statement_text.dart';
import '../widgets/balance_amount_text.dart';
import '../widgets/balance_status_badge.dart';
import '../widgets/delete_transaction_confirm_dialog.dart';
import '../widgets/transaction_change_history.dart';
import '../widgets/transaction_list_tile.dart';
import 'statement_page.dart';
import 'transaction_edit_page.dart';

/// Opening a person shows their current balance/status and full
/// history, newest first (User Story 2).
class PersonDetailPage extends StatelessWidget {
  const PersonDetailPage({required this.personId, super.key});

  final String personId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<PersonDetailCubit>()..subscribe(personId),
        ),
        // 021: the conflict badge on each history row (FR-035).
        BlocProvider(create: (_) => getIt<SyncConflictsCubit>()..subscribe()),
      ],
      child: _PersonDetailView(personId: personId),
    );
  }
}

class _PersonDetailView extends StatelessWidget {
  const _PersonDetailView({required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      appBar: AppTopBar(
        // The global-FAB "record transaction" flow (`PeopleListPage`) can
        // land here via `context.push('/people/$id')` after the form pops
        // with no bound personId, which is always poppable — but this page
        // can in principle be reached with nothing to pop back to, so the
        // fallback keeps a user from being stranded. When something IS
        // poppable (e.g. reached by tapping a row in `PeopleListPage`/
        // `HomePage`), the default back button still applies so "back"
        // returns to that originating screen.
        leading: Navigator.canPop(context)
            ? null
            : IconButton(
                icon: const BackButtonIcon(),
                tooltip: l10n.peopleListTitle,
                onPressed: () => context.go('/people'),
              ),
        title: BlocSelector<PersonDetailCubit, PersonDetailState, String>(
          selector: (state) => state.person?.name ?? '',
          builder: (context, name) => Text(name),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.commonEdit,
            onPressed: () => _editPerson(context),
          ),
          BlocSelector<PersonDetailCubit, PersonDetailState, int>(
            selector: (state) => _balanceSign(state.balance),
            builder: (context, sign) => sign == 0
                ? const SizedBox.shrink()
                : AppRowMenu(
                    tooltip: l10n.commonMoreActions,
                    icon: Icons.volunteer_activism_outlined,
                    label: sign > 0
                        ? l10n.forgiveAction
                        : l10n.forgivenByThemAction,
                    onSelected: () => unawaited(_forgive(context)),
                  ),
          ),
        ],
      ),
      body: BlocConsumer<PersonDetailCubit, PersonDetailState>(
        listenWhen: (previous, current) =>
            (current.status == PersonDetailStatus.success &&
                current.failure != null &&
                previous.failure != current.failure) ||
            (previous.pendingDelete == null && current.pendingDelete != null),
        listener: (context, state) {
          if (state.pendingDelete != null) {
            unawaited(_showDeleteDialog(context, state));
            return;
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.messageFor(state.failure))),
            );
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == PersonDetailStatus.failure ||
              state.person == null ||
              state.balance == null) {
            return AppEmptyView(
              icon: Icons.error_outline,
              title: l10n.errorLoadTitle,
              message: l10n.messageFor(state.failure),
              actionLabel: l10n.commonRetry,
              onAction: () => context.read<PersonDetailCubit>().resubscribe(),
            );
          }

          final person = state.person!;
          final balance = state.balance!;
          final locale = Localizations.localeOf(context).languageCode;
          final formatter = EgpFormatter(locale: locale);
          final net = balance.net;
          // 018: a blocked balance (a currency with no exchange rate) has
          // no primary-currency net; its per-currency amounts are shown in
          // their own currencies instead (FR-009/FR-010).
          final amountText = net != null
              ? formatter.formatWithSymbol(net.abs())
              : formatNativeNets(balance.nativeNets, locale: locale);
          final status = balance.status;
          final headline = switch (status) {
            RelationshipStatus.theyOweYou => l10n.personDetailTheyOweYou(
              person.name,
              amountText,
            ),
            RelationshipStatus.youOweThem => l10n.personDetailYouOweThem(
              person.name,
              amountText,
            ),
            RelationshipStatus.settled => l10n.personDetailSettled,
            // Opposite-direction currencies with a missing rate: the
            // direction itself is unknown until a rate is set.
            null => person.name,
          };
          // The headline is the single most important number on this
          // screen — color it the same way its amount is colored
          // everywhere else (Overview rows, the balance badge, transaction
          // amounts) instead of leaving it in the default text color.
          final balancesAfter = runningBalances(state.history);
          final call = callUri(person.phoneNumber);
          // The statement is typed in for the user to read and send; with
          // nothing to state yet, the chat opens empty.
          final whatsApp = whatsAppUri(
            person.phoneNumber,
            message: state.history.any(countsInBalance)
                ? _statement(context, state).toText()
                : '',
          );
          final headlineColor = switch (status) {
            RelationshipStatus.theyOweYou => context.financeColors.positive,
            RelationshipStatus.youOweThem => context.financeColors.negative,
            RelationshipStatus.settled || null => null,
          };

          // One scroll view for the header and the history, so a long name,
          // a rate-needed banner, landscape, or a large system font can
          // never squeeze the history out or overflow the screen.
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  // CustomScrollView has no padding of its own: under glass
                  // the header takes the top inset, the history the bottom.
                  padding:
                      const EdgeInsets.all(AppSpacing.md) +
                      AppGlassInsets.of(context).copyWith(bottom: 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline,
                        style: AppTypography.headline.copyWith(
                          color: headlineColor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // Wraps rather than overflowing when the badge and the
                      // repayment action don't fit on one line.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (status != null)
                            BalanceStatusBadge(status: status),
                          if (status != RelationshipStatus.settled)
                            FilledButton.tonalIcon(
                              onPressed: () => _recordRepayment(context),
                              icon: const Icon(Icons.undo),
                              label: Text(l10n.recordRepaymentAction),
                            ),
                          if (state.history.any(countsInBalance))
                            OutlinedButton.icon(
                              onPressed: () => _shareStatement(context, state),
                              icon: const Icon(Icons.ios_share_outlined),
                              label: Text(l10n.statementShareAction),
                            ),
                          if (whatsApp != null)
                            OutlinedButton.icon(
                              onPressed: () => _open(context, whatsApp),
                              icon: const Icon(Icons.chat_outlined),
                              label: Text(l10n.personWhatsAppAction),
                            ),
                          if (call != null)
                            OutlinedButton.icon(
                              onPressed: () => _open(context, call),
                              icon: const Icon(Icons.call_outlined),
                              label: Text(l10n.personCallAction),
                            ),
                        ],
                      ),
                      for (final net in socialNets(state.history)) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _SocialNetLine(net: net),
                      ],
                      if (balance.isBlocked) ...[
                        const SizedBox(height: AppSpacing.sm),
                        RateNeededBanner(
                          missingRatesFor: balance.missingRatesFor,
                          onSetRate: () => openExchangeRateSettings(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: Divider(height: 1)),
              if (state.history.isEmpty)
                SliverFillRemaining(
                  child: AppEmptyView(
                    title: l10n.historyEmptyTitle,
                    message: l10n.historyEmptyMessage(person.name),
                    actionLabel: l10n.recordTransactionAction,
                    onAction: () => _recordTransaction(context),
                  ),
                )
              else
                SliverPadding(
                  // Clears the FAB so the last row's amount and delete
                  // action are never hidden underneath it.
                  padding:
                      const EdgeInsets.only(bottom: 88) +
                      AppGlassInsets.of(context).copyWith(top: 0),
                  sliver: SliverList.separated(
                    // Newest first (001 FR-010 as amended): the state keeps
                    // the history oldest first, so rows are read backwards.
                    itemCount: state.history.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    itemBuilder: (context, index) {
                      final row = state.history.length - 1 - index;
                      final transaction = state.history[row];
                      return BlocSelector<
                        SyncConflictsCubit,
                        SyncConflictsState,
                        SyncConflictItem?
                      >(
                        selector: (conflicts) => conflicts.itemFor(
                          ConflictEntityType.moneyTransaction,
                          transaction.id,
                        ),
                        builder: (context, conflict) => TransactionListTile(
                          transaction: transaction,
                          balanceAfter: balancesAfter[row],
                          primaryCurrency: state.primaryCurrency,
                          occasionName:
                              state.occasionNames[transaction.occasionId],
                          onTap: () =>
                              _editTransaction(context, transaction, person),
                          onEditedTap: () => showTransactionChangeHistory(
                            context,
                            transaction,
                          ),
                          onDelete: () => context
                              .read<PersonDetailCubit>()
                              .requestDelete(transaction),
                          conflictBadge: conflict == null
                              ? null
                              : ConflictBadge(
                                  onTap: () => showConflictResolutionSheet(
                                    context,
                                    conflict,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: AppFab(
        onPressed: () => _recordTransaction(context),
        tooltip: l10n.recordTransactionAction,
        child: const Icon(Icons.add),
      ),
    );
  }

  // 021: none of the pushes below reloads on return — the page is a live
  // subscription, so the change is already on screen (the 004 fix).
  Future<void> _recordTransaction(BuildContext context) =>
      context.push<MoneyTransaction?>('/transactions/new?personId=$personId');

  Future<void> _recordRepayment(BuildContext context) =>
      context.push('/people/$personId/repayment');

  /// 1 when the person owes the user in every currency, -1 when the user
  /// owes them in every currency, 0 when settled or mixed: letting go of a
  /// mixed balance would settle debts in both directions at once.
  static int _balanceSign(PersonBalance? balance) {
    final signs = {
      for (final net in balance?.nativeNets ?? const <Money>[])
        if (!net.isZero) net.minorUnits.sign,
    };
    return signs.length == 1 ? signs.single : 0;
  }

  Future<void> _forgive(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PersonDetailCubit>();
    final balance = cubit.state.balance;
    if (balance == null) return;
    final name = cubit.state.person?.name ?? '';
    final amount = formatNativeNets(
      balance.nativeNets,
      locale: Localizations.localeOf(context).languageCode,
    );
    final theyOwe = _balanceSign(balance) > 0;
    final confirmed = await showAppConfirmDialog(
      context,
      title: theyOwe ? l10n.forgiveAction : l10n.forgivenByThemAction,
      message: theyOwe
          ? l10n.forgiveConfirmMessage(name, amount)
          : l10n.forgivenByThemConfirmMessage(name, amount),
      confirmLabel: l10n.forgiveConfirmAction,
      cancelLabel: l10n.commonCancel,
    );
    if (confirmed) await cubit.forgiveBalance();
  }

  /// Screenshots are blocked by default, so this is how a balance is sent
  /// to the person it is with.
  Future<void> _shareStatement(BuildContext context, PersonDetailState state) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StatementPage(statement: _statement(context, state)),
        ),
      );

  PersonStatement _statement(BuildContext context, PersonDetailState state) =>
      PersonStatement.of(
        l10n: AppLocalizations.of(context)!,
        locale: Localizations.localeOf(context).languageCode,
        personName: state.person?.name ?? '',
        history: state.history,
        asOf: DateTime.now(),
      );

  /// Hands [uri] to the phone app or WhatsApp.
  Future<void> _open(BuildContext context, Uri uri) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      // No app on this device handles the link; reported below.
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.personContactFailed)));
    }
  }

  Future<void> _editPerson(BuildContext context) =>
      context.push('/people/$personId/edit');

  Future<void> _editTransaction(
    BuildContext context,
    MoneyTransaction transaction,
    Person person,
  ) => context.push<MoneyTransaction?>(
    '/transactions/${transaction.id}/edit',
    extra: TransactionEditArgs(transaction: transaction, person: person),
  );

  Future<void> _showDeleteDialog(
    BuildContext context,
    PersonDetailState state,
  ) async {
    final pending = state.pendingDelete;
    if (pending == null) return;
    final cubit = context.read<PersonDetailCubit>();
    final confirmed = await showDeleteTransactionConfirmDialog(
      context,
      laterRepaymentCount: pending.impact.laterRepaymentCount,
      personName: state.person?.name,
      resultingNet: pending.impact.resultingNet,
    );
    if (confirmed) {
      await cubit.confirmDelete();
    } else {
      cubit.cancelDelete();
    }
  }
}

/// Occasion money between the user and this person (022 Q1): shown apart,
/// and never part of the balance above it.
class _SocialNetLine extends StatelessWidget {
  const _SocialNetLine({required this.net});

  final Money net;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final amount = EgpFormatter(
      locale: Localizations.localeOf(context).languageCode,
    ).formatWithSymbol(net.abs());
    return Row(
      children: [
        Icon(Icons.celebration_outlined, size: 18, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            net.isPositive
                ? l10n.personSocialYouGaveMore(amount)
                : net.isNegative
                ? l10n.personSocialTheyGaveMore(amount)
                : l10n.personSocialEven,
            style: AppTypography.bodyMuted.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
