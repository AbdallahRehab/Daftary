import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/feature_flags.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../sms_import/presentation/routes.dart';
import 'quick_action_button.dart';

/// Home's one-tap shortcuts into the existing entry forms (012 T027,
/// FR-007/FR-008). No form is built here — every action pushes an
/// already-shipped route, pre-set where the route supports it.
///
/// The Occasion and Scan slots front whole features, so they are rendered
/// only when their flag is on (never a live route to a missing screen).
/// The flags default to the compile-time constants and are overridable so
/// both states stay testable.
///
/// Only the four everyday actions show at first (024); "More" reveals the
/// rest in place.
class QuickActionRow extends StatefulWidget {
  const QuickActionRow({
    super.key,
    this.onReturn,
    this.showOccasion = kOccasionsFeatureEnabled,
    this.showScan = kOcrScanFeatureEnabled,
    this.showBankMessage = kBankMessageImportFeatureEnabled,
    this.smsCapabilityAvailable,
  });

  /// Called after any pushed route pops, so Home can refresh (FR-011).
  final VoidCallback? onReturn;
  final bool showOccasion;
  final bool showScan;

  /// 023: the "Bank message" slot (gated by
  /// [kBankMessageImportFeatureEnabled], never by the SMS capability).
  final bool showBankMessage;

  /// Resolves, on tap only, whether the SMS inbox can be read here
  /// (`GetSmsCapability`). `null` means it cannot: the action opens Paste.
  final Future<bool> Function()? smsCapabilityAvailable;

  static const String addExpenseLocation = '/finance/entries/new?type=expense';
  static const String addIncomeLocation = '/finance/entries/new?type=income';
  static const String addPersonLocation = '/people/new';
  static const String moneyReceivedLocation =
      '/transactions/new?direction=received';
  static const String moneyGivenLocation = '/transactions/new?direction=given';
  static const String addOccasionLocation = '/occasions/new';
  static const String scanPaperLocation = '/ocr/scan';

  /// Bank message, Android with the SMS capability: the hub (scan + list).
  static const String bankMessageHubLocation = BankMessagesRoutes.hub;

  /// Bank message everywhere else (iOS, macOS, Android without READ_SMS):
  /// the Paste screen.
  static const String bankMessagePasteLocation = BankMessagesRoutes.paste;

  /// Where the Bank message action goes (ui-contract §2).
  static String bankMessageLocation({required bool smsCapabilityAvailable}) =>
      smsCapabilityAvailable
      ? bankMessageHubLocation
      : bankMessagePasteLocation;

  /// The tile that reveals the less frequent actions.
  static const Key moreKey = ValueKey('quick_action_more');

  @override
  State<QuickActionRow> createState() => _QuickActionRowState();
}

class _QuickActionRowState extends State<QuickActionRow> {
  static const double _spacing = AppSpacing.sm;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Future<void> open(String location) async {
      await context.push<void>(location);
      widget.onReturn?.call();
    }

    Future<void> openBankMessage() async {
      // `GetSmsCapability` never throws; no resolver means Paste.
      final available = await widget.smsCapabilityAvailable?.call() ?? false;
      if (!context.mounted) return;
      await open(
        QuickActionRow.bankMessageLocation(smsCapabilityAvailable: available),
      );
    }

    final actions = <(IconData, String, String)>[
      (
        Icons.call_made,
        l10n.homeQuickMoneyGiven,
        QuickActionRow.moneyGivenLocation,
      ),
      (
        Icons.call_received,
        l10n.homeQuickMoneyReceived,
        QuickActionRow.moneyReceivedLocation,
      ),
      (
        Icons.remove_circle_outline,
        l10n.homeQuickAddExpense,
        QuickActionRow.addExpenseLocation,
      ),
      (
        Icons.add_circle_outline,
        l10n.homeQuickAddIncome,
        QuickActionRow.addIncomeLocation,
      ),
      if (_expanded) ...[
        (
          Icons.person_add_alt_1_outlined,
          l10n.homeQuickAddPerson,
          QuickActionRow.addPersonLocation,
        ),
        if (widget.showOccasion)
          (
            Icons.celebration_outlined,
            l10n.homeQuickAddOccasion,
            QuickActionRow.addOccasionLocation,
          ),
        if (widget.showScan)
          (
            Icons.document_scanner_outlined,
            l10n.homeQuickScanPaper,
            QuickActionRow.scanPaperLocation,
          ),
      ],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Evenly fills the available width with as many default-width
        // tiles per line as fit (never fewer than three), wrapping the rest
        // — works at narrow phone widths and mirrors naturally under RTL.
        var tileWidth = QuickActionButton.defaultWidth;
        if (constraints.hasBoundedWidth) {
          final perLine = math.max(
            3,
            ((constraints.maxWidth + _spacing) / (tileWidth + _spacing))
                .floor(),
          );
          // Floored so accumulated fractions never push the last tile of a
          // line onto the next one.
          tileWidth =
              ((constraints.maxWidth - _spacing * (perLine - 1)) / perLine)
                  .floorToDouble();
        }
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final (icon, label, location) in actions)
              QuickActionButton(
                key: ValueKey(location),
                icon: icon,
                label: label,
                width: tileWidth,
                onPressed: () => open(location),
              ),
            if (_expanded && widget.showBankMessage)
              QuickActionButton(
                key: const ValueKey('quick_action_bank_message'),
                icon: Icons.sms_outlined,
                label: l10n.smsImportHomeQuickAction,
                width: tileWidth,
                onPressed: openBankMessage,
              ),
            if (!_expanded)
              QuickActionButton(
                key: QuickActionRow.moreKey,
                icon: Icons.more_horiz,
                label: l10n.homeQuickMore,
                width: tileWidth,
                onPressed: () async => setState(() => _expanded = true),
              ),
          ],
        );
      },
    );
  }
}
