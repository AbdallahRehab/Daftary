import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/settings_section.dart';

/// Settings → About and privacy (024): in short, where the user's records
/// live and what leaves the phone. Must say the same as
/// `docs/store/privacy-policy.md`.
// TODO(owner): add the contact email and the published policy link once
// they exist (docs/store/play-release-checklist.md).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const String location = '/settings/about';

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
