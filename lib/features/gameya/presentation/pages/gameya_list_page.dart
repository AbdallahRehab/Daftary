import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/date/app_date_formatter.dart';
import '../../../../core/design_system/app_button.dart';
import '../../../../core/design_system/app_card.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../domain/entities/gameya.dart';
import '../cubit/gameya_cubit.dart';

/// The user's gam'eyas (024): what is due now and when each pot comes.
class GameyaListPage extends StatelessWidget {
  const GameyaListPage({super.key});

  static const String location = '/gameya';
  static const String newLocation = '/gameya/new';
  static String detailLocation(String id) => '/gameya/$id';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => getIt<GameyaCubit>()..subscribe(),
      child: AppScaffold(
        appBar: AppTopBar(title: Text(l10n.gameyaTitle)),
        body: BlocBuilder<GameyaCubit, GameyaState>(
          builder: (context, state) {
            final gameyas = state.gameyas;
            if (gameyas == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding:
                  const EdgeInsets.all(AppSpacing.md) +
                  AppGlassInsets.of(context),
              children: [
                Text(l10n.gameyaDescription, style: AppTypography.body),
                const SizedBox(height: AppSpacing.md),
                for (final gameya in gameyas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _GameyaCard(gameya: gameya),
                  ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.gameyaAddAction,
                  icon: Icons.add,
                  onPressed: () => context.push(newLocation),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GameyaCard extends StatelessWidget {
  const _GameyaCard({required this.gameya});

  final Gameya gameya;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final money = EgpFormatter(locale: locale);
    final dates = AppDateFormatter(locale: locale);
    final colors = Theme.of(context).colorScheme;
    final late = gameya.unpaidOn(DateTime.now()).length;
    final next = gameya.nextTurn;
    return AppCard(
      onTap: () => context.push(GameyaListPage.detailLocation(gameya.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(gameya.name, style: AppTypography.title),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.gameyaPotOn(
              money.formatWithSymbol(gameya.pot),
              dates.format(gameya.myDate),
            ),
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            next == null
                ? l10n.gameyaFullyPaid
                : late > 0
                ? l10n.gameyaDueNow(
                    money.formatWithSymbol(gameya.installments(late)),
                  )
                : l10n.gameyaNextPayment(dates.format(gameya.dateOf(next))),
            style: AppTypography.bodyMuted.copyWith(
              color: late > 0 ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
