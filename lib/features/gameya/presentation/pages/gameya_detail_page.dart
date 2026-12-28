import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date/app_date_formatter.dart';
import '../../../../core/design_system/app_confirm_dialog.dart';
import '../../../../core/design_system/app_empty_view.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../domain/entities/gameya.dart';
import '../cubit/gameya_cubit.dart';

/// One gam'eya: the totals, then every installment with a tick for paid and
/// the user's own turn marked (024).
class GameyaDetailPage extends StatelessWidget {
  const GameyaDetailPage({required this.gameyaId, super.key});

  final String gameyaId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<GameyaCubit>()..subscribe(),
    child: _GameyaDetailView(gameyaId: gameyaId),
  );
}

class _GameyaDetailView extends StatelessWidget {
  const _GameyaDetailView({required this.gameyaId});

  final String gameyaId;

  Future<void> _delete(BuildContext context, Gameya gameya) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GameyaCubit>();
    final navigator = Navigator.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.gameyaDeleteAction,
      message: l10n.gameyaDeleteMessage(gameya.name),
      confirmLabel: l10n.commonDelete,
      cancelLabel: l10n.commonCancel,
      isDestructive: true,
    );
    if (!confirmed) return;
    if (await cubit.delete(gameya) && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<GameyaCubit, GameyaState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.messageFor(state.failure)))),
      builder: (context, state) {
        final gameya = state.byId(gameyaId);
        return AppScaffold(
          appBar: AppTopBar(
            title: Text(gameya?.name ?? l10n.gameyaTitle),
            actions: [
              if (gameya != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.gameyaDeleteAction,
                  onPressed: () => unawaited(_delete(context, gameya)),
                ),
            ],
          ),
          body: gameya != null
              ? _Schedule(gameya: gameya)
              : state.gameyas == null
              ? const Center(child: CircularProgressIndicator())
              : AppEmptyView(
                  icon: Icons.groups_outlined,
                  title: l10n.gameyaNotFound,
                  message: l10n.gameyaDescription,
                ),
        );
      },
    );
  }
}

class _Schedule extends StatelessWidget {
  const _Schedule({required this.gameya});

  final Gameya gameya;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final money = EgpFormatter(locale: locale);
    final dates = AppDateFormatter(locale: locale);
    final late = gameya.unpaidOn(DateTime.now()).toSet();
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
      children: [
        Text(
          l10n.gameyaPotOn(
            money.formatWithSymbol(gameya.pot),
            dates.format(gameya.myDate),
          ),
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.gameyaProgress(
            money.formatWithSymbol(gameya.paid),
            money.formatWithSymbol(gameya.left),
          ),
          style: AppTypography.body,
        ),
        const Divider(height: AppSpacing.xl),
        for (var turn = 1; turn <= gameya.members; turn++)
          CheckboxListTile(
            value: gameya.paidTurns.contains(turn),
            onChanged: (paid) => unawaited(
              context.read<GameyaCubit>().setPaid(
                gameya,
                turn,
                paid: paid ?? false,
              ),
            ),
            tileColor: turn == gameya.myTurn ? colors.secondaryContainer : null,
            title: Text(l10n.gameyaInstallment('$turn')),
            subtitle: Text(
              [
                dates.format(gameya.dateOf(turn)),
                if (turn == gameya.myTurn) l10n.gameyaMyTurn,
                if (late.contains(turn)) l10n.gameyaNotPaidYet,
              ].join(' · '),
              style: late.contains(turn)
                  ? TextStyle(color: colors.error)
                  : null,
            ),
            secondary: Text(money.formatWithSymbol(gameya.installment)),
          ),
      ],
    );
  }
}
