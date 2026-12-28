import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// The overflow menu of a list row (024). An action that removes the row
/// lives here rather than as a button beside the amount, where a stray tap
/// could trigger it.
class AppRowMenu extends StatelessWidget {
  const AppRowMenu({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final VoidCallback onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
    tooltip: tooltip,
    enabled: enabled,
    itemBuilder: (context) => [
      PopupMenuItem<void>(
        onTap: onSelected,
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(label)),
          ],
        ),
      ),
    ],
  );
}
