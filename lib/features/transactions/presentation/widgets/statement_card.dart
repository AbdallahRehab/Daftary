import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../person_statement_text.dart';

/// The statement as it looks in the picture sent to the person (024).
/// Always in the light theme and at a fixed width and text size, so the
/// picture is the same whatever phone it was made on.
class StatementCard extends StatelessWidget {
  const StatementCard({required this.statement, super.key});

  static const double width = 360;

  /// Older rows are counted instead of listed: a picture of a very long
  /// history is unreadable, and too tall for some phones to draw.
  static const int maxLines = 40;

  final PersonStatement statement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = buildLightTheme();
    final muted = AppTypography.bodyMuted.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final lines = statement.lines;
    final hidden = lines.length > maxLines ? lines.length - maxLines : 0;
    return Theme(
      data: theme,
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: width,
          color: theme.colorScheme.surface,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: DefaultTextStyle(
            style: AppTypography.body.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(statement.title, style: AppTypography.title),
                Text(statement.asOf, style: muted),
                const Divider(height: AppSpacing.lg),
                if (hidden > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(l10n.statementEarlier(hidden), style: muted),
                  ),
                for (final line in lines.skip(hidden))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(line.date, style: muted),
                        Text(line.what),
                      ],
                    ),
                  ),
                const Divider(height: AppSpacing.lg),
                for (final line in statement.closing)
                  Text(line, style: AppTypography.title),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.statementMadeWith, style: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
