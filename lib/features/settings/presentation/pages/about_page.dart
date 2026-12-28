import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/diagnostics/crash_log.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../data_privacy/domain/services/share_service.dart';
import '../widgets/settings_section.dart';

/// Settings → About and privacy (024): in short, where the user's records
/// live and what leaves the phone. Must say the same as
/// `docs/store/privacy-policy.md`.
// TODO(owner): add the contact email and the published policy link once
// they exist (docs/store/play-release-checklist.md).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const String location = '/settings/about';

  /// Shows the whole report before anything is shared, so the user can see
  /// it holds no names or amounts.
  Future<void> _showProblemReport(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final log = getIt<CrashLog>();
    final report = await log.read();
    if (!context.mounted) return;
    if (report == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.problemReportEmpty)));
      return;
    }
    final send = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.problemReportTitle),
        scrollable: true,
        // Code locations read left to right in every language.
        content: Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(report, style: AppTypography.bodyMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.problemReportSend),
          ),
        ],
      ),
    );
    if (send != true) return;
    final result = await getIt<ShareService>().shareText(text: report);
    if (result.isLeft()) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.statementShareFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final facts = [
      (Icons.phone_android_outlined, l10n.aboutPrivacyOnPhone),
      (Icons.cloud_outlined, l10n.aboutPrivacyBackup),
      (Icons.sms_outlined, l10n.aboutPrivacyBankMessages),
      (Icons.document_scanner_outlined, l10n.aboutPrivacyScans),
      (Icons.auto_awesome_outlined, l10n.aboutPrivacyAssistant),
      (Icons.block_outlined, l10n.aboutPrivacyNoAds),
      (Icons.delete_outline, l10n.aboutPrivacyDeletion),
    ];
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        children: [
          Text(l10n.appTitle, style: AppTypography.title),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.aboutTagline, style: AppTypography.body),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.privacy_tip_outlined,
            title: l10n.aboutPrivacyTitle,
            child: Column(
              children: [
                for (final (icon, text) in facts)
                  ListTile(leading: Icon(icon), title: Text(text)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.bug_report_outlined,
            title: l10n.problemReportTitle,
            child: ListTile(
              title: Text(l10n.problemReportTile),
              subtitle: Text(l10n.problemReportSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => unawaited(_showProblemReport(context)),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.code_outlined,
            title: l10n.aboutLicensesTitle,
            child: ListTile(
              title: Text(l10n.aboutLicensesTile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
