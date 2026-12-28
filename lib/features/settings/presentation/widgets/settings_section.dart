import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_card.dart';
import '../../../../core/design_system/tokens.dart';

/// A titled, icon-led group of related settings controls, sharing one
/// [AppCard] surface — the same grouping language used for every other
/// multi-item surface in the app (Overview, the duplicate-match picker).
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.icon,
    required this.title,
    required this.child,
    super.key,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onSurfaceVariant = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.xs,
            left: AppSpacing.xs,
            right: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Text(
                title,
                style: AppTypography.label.copyWith(color: onSurfaceVariant),
              ),
            ],
          ),
        ),
        AppCard(padding: EdgeInsets.zero, child: child),
      ],
    );
  }
}
