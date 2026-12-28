import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date/app_date_formatter.dart';
import '../../../../core/design_system/app_card.dart';
import '../../../../core/design_system/app_empty_view.dart';
import '../../../../core/design_system/app_row_menu.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../domain/entities/recurring_entry.dart';
import '../cubit/recurring_entries_cubit.dart';
import '../widgets/category_display_name.dart';
import '../widgets/category_icon_registry.dart';

/// Income and expenses that repeat (024). The ones due are recorded or
/// skipped here, one occurrence at a time.
class RecurringEntriesPage extends StatelessWidget {
  const RecurringEntriesPage({super.key});

  static const String location = '/finance/recurring';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => getIt<RecurringEntriesCubit>()..subscribe(),
      child: AppScaffold(
        appBar: AppTopBar(title: Text(l10n.recurringTitle)),
        body: BlocConsumer<RecurringEntriesCubit, RecurringEntriesState>(
          listenWhen: (previous, current) =>
              current.failure != null && previous.failure != current.failure,
          listener: (context, state) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.messageFor(state.failure))),
            ),
          builder: (context, state) {
            final entries = state.entries;
            if (entries == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (entries.isEmpty) {
              return AppEmptyView(
                icon: Icons.event_repeat_outlined,
                title: l10n.recurringEmptyTitle,
                message: l10n.recurringEmptyMessage,
              );
            }
            return ListView(
              padding:
                  const EdgeInsets.all(AppSpacing.md) +
                  AppGlassInsets.of(context),
              children: [
                for (final entry in entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _RecurringCard(entry: entry, busy: state.busy),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RecurringCard extends StatelessWidget {
  const _RecurringCard({required this.entry, required this.busy});

  final RecurringEntry entry;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RecurringEntriesCubit>();
    final locale = Localizations.localeOf(context).languageCode;
    final amount = EgpFormatter(locale: locale).formatWithSymbol(entry.amount);
    final date = AppDateFormatter(locale: locale).format(entry.nextDate);
    final due = entry.isDueOn(DateTime.now());
    final categoryName = entry.categoryName;
    final title = categoryName == null
        ? l10n.recurringCategoryDeleted
        : categoryDisplayNameFor(
            l10n,
            iconKey: entry.categoryIcon!,
            name: categoryName,
          );
    final repeats = switch (entry.repeats) {
      EntryRepeat.weekly => l10n.repeatWeekly,
      EntryRepeat.monthly => l10n.repeatMonthly,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.title)),
              AppRowMenu(
                tooltip: l10n.rowMenuTooltip(title),
                icon: Icons.stop_circle_outlined,
                label: l10n.recurringStopAction,
                enabled: !busy,
                onSelected: () => unawaited(cubit.stop(entry)),
              ),
            ],
          ),
          Text(
            amount,
            style: AppTypography.amount.copyWith(
              color: CategoryIconRegistry.colorFor(context, entry.type),
            ),
          ),
          if (entry.note case final note? when note.isNotEmpty) Text(note),
          const SizedBox(height: AppSpacing.xs),
          Text(
            due ? l10n.recurringDue(date) : l10n.recurringNext(repeats, date),
            style: AppTypography.bodyMuted.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (due) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilledButton(
                  onPressed: busy || categoryName == null
                      ? null
                      : () => unawaited(cubit.record(entry)),
                  child: Text(l10n.recurringRecordAction),
                ),
                TextButton(
                  onPressed: busy ? null : () => unawaited(cubit.skip(entry)),
                  child: Text(l10n.recurringSkipAction),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
