import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../cloud_sync/presentation/pages/sync_settings_page.dart';
import '../../../cloud_sync/presentation/widgets/sync_status_subtitle.dart';
import '../../../currency/presentation/pages/currency_settings_page.dart';
import '../../../data_privacy/presentation/pages/backup_page.dart';
import '../../../insights_notifications/presentation/pages/notification_settings_page.dart';
import '../../../sms_import/presentation/routes.dart';
import '../debug/debug_seed_tile.dart';
import '../widgets/settings_section.dart';
import 'about_page.dart';
import 'appearance_settings_page.dart';

/// Settings: five groups of links (024), most important first — keeping the
/// records safe — and the one irreversible action last. Every setting has
/// its own screen.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        children: [
          SettingsSection(
            icon: Icons.folder_outlined,
            title: l10n.settingsDataSectionTitle,
            child: Column(
              children: [
                ListTile(
                  key: const Key('settings_sync_entry'),
                  leading: const Icon(Icons.cloud_sync_outlined),
                  title: Text(l10n.syncSettingsTitle),
                  subtitle: const SyncStatusSubtitle(),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(SyncSettingsRoutes.settings),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                ListTile(
                  key: const Key('settings_backup_entry'),
                  leading: const Icon(Icons.enhanced_encryption_outlined),
                  title: Text(l10n.backupTitle),
                  subtitle: Text(l10n.backupSubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(BackupPage.location),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                ListTile(
                  leading: const Icon(Icons.ios_share_outlined),
                  title: Text(l10n.settingsExportTile),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/export'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.shield_outlined,
            title: l10n.securitySettingsTitle,
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.appLockSettingsSectionTitle),
              subtitle: Text(l10n.securitySettingsTileSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/security'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.payments_outlined,
            title: l10n.settingsMoneySectionTitle,
            child: Column(
              children: [
                ListTile(
                  key: const Key('settings_currency_entry'),
                  leading: const Icon(Icons.currency_exchange_outlined),
                  title: Text(l10n.currencySettingsTitle),
                  subtitle: Text(l10n.currencySettingsEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(CurrencyRoutes.settings),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                ListTile(
                  key: const Key('settings_notifications_entry'),
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(l10n.notificationSettingsTitle),
                  subtitle: Text(l10n.notificationSettingsEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push(NotificationSettingsRoutes.settings),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                // On every platform, since paste works everywhere (023).
                ListTile(
                  key: const Key('settings_bank_messages_entry'),
                  leading: const Icon(Icons.account_balance_outlined),
                  title: Text(l10n.smsImportSettingsTitle),
                  subtitle: Text(l10n.smsImportSettingsEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(BankMessagesRoutes.settings),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                ListTile(
                  key: const Key('settings_ai_assistant_entry'),
                  leading: const Icon(Icons.smart_toy_outlined),
                  title: Text(l10n.aiSettingsTitle),
                  subtitle: Text(l10n.aiAssistantHomeEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings/ai-assistant'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.palette_outlined,
            title: l10n.settingsLookSectionTitle,
            child: ListTile(
              key: const Key('settings_appearance_entry'),
              leading: const Icon(Icons.translate_outlined),
              title: Text(l10n.settingsAppearanceTile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppearanceSettingsPage.location),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SettingsSection(
            icon: Icons.help_outline,
            title: l10n.settingsHelpSectionTitle,
            child: Column(
              children: [
                ListTile(
                  key: const Key('settings_financial_education_entry'),
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(l10n.finEduTitle),
                  subtitle: Text(l10n.finEduSettingsEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/financial-education'),
                ),
                const Divider(height: 1, indent: AppSpacing.md),
                ListTile(
                  key: const Key('settings_about_entry'),
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.aboutTitle),
                  subtitle: Text(l10n.aboutEntrySubtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AboutPage.location),
                ),
              ],
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.lg),
            const SettingsSection(
              icon: Icons.bug_report_outlined,
              title: 'Debug',
              child: DebugSeedTile(),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          // Last on the page, and in the theme's error color, so the one
          // irreversible action is never mistaken for a preference
          // (013 FR-013).
          SettingsSection(
            icon: Icons.warning_amber_outlined,
            title: l10n.settingsDangerZoneTitle,
            child: ListTile(
              iconColor: error,
              textColor: error,
              leading: const Icon(Icons.delete_forever_outlined),
              title: Text(l10n.settingsDeleteDataTile),
              subtitle: Text(l10n.settingsDeleteDataSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/delete-data'),
            ),
          ),
        ],
      ),
    );
  }
}
