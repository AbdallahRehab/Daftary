import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/app_language.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/entities/glass_appearance.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/glass_level_selector.dart';
import '../widgets/glass_preview.dart';
import '../widgets/settings_section.dart';

/// Settings → Look & language (024): the language, the theme and the glass
/// effect. `SettingsCubit` is root-scoped and already provided above
/// `MaterialApp.router` (main.dart), so this page reads it directly.
class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  static const String location = '/settings/appearance';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.settingsLookSectionTitle)),
      body: BlocConsumer<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) =>
            (!previous.isPersistFailing && current.isPersistFailing) ||
            (!previous.isThemeModePersistFailing &&
                current.isThemeModePersistFailing) ||
            (!previous.isGlassPersistFailing && current.isGlassPersistFailing),
        listener: (context, state) {
          // Priority when several fail at once: glass, then theme, then
          // language.
          final message = state.isGlassPersistFailing
              ? l10n.glassSaveFailed
              : state.isThemeModePersistFailing
              ? l10n.themeSaveFailed
              : l10n.settingsSaveFailed;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        // Only the language and theme groups read the state here; the
        // Appearance group selects its own slice, so glass changes rebuild
        // just that group.
        buildWhen: (previous, current) =>
            previous.language != current.language ||
            previous.followsDeviceLanguage != current.followsDeviceLanguage ||
            previous.themeMode != current.themeMode,
        builder: (context, state) {
          return ListView(
            padding:
                const EdgeInsets.all(AppSpacing.md) +
                AppGlassInsets.of(context),
            children: [
              SettingsSection(
                icon: Icons.translate_outlined,
                title: l10n.languageSectionTitle,
                child: RadioGroup<AppLanguage?>(
                  groupValue: state.followsDeviceLanguage
                      ? null
                      : state.language,
                  onChanged: context.read<SettingsCubit>().changeLanguage,
                  child: Column(
                    children: [
                      RadioListTile<AppLanguage?>(
                        title: Text(l10n.languageEnglish),
                        value: AppLanguage.english,
                      ),
                      const Divider(height: 1, indent: AppSpacing.md),
                      RadioListTile<AppLanguage?>(
                        title: Text(l10n.languageArabic),
                        value: AppLanguage.arabic,
                      ),
                      const Divider(height: 1, indent: AppSpacing.md),
                      // `null` is "same as the device".
                      RadioListTile<AppLanguage?>(
                        title: Text(l10n.languageSameAsDevice),
                        value: null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SettingsSection(
                icon: Icons.dark_mode_outlined,
                title: l10n.themeSectionTitle,
                child: RadioGroup<AppThemeMode>(
                  groupValue: state.themeMode,
                  onChanged: (mode) => mode == null
                      ? null
                      : context.read<SettingsCubit>().changeThemeMode(mode),
                  child: Column(
                    children: [
                      RadioListTile<AppThemeMode>(
                        title: Text(l10n.themeLight),
                        value: AppThemeMode.light,
                      ),
                      const Divider(height: 1, indent: AppSpacing.md),
                      RadioListTile<AppThemeMode>(
                        title: Text(l10n.themeDark),
                        value: AppThemeMode.dark,
                      ),
                      const Divider(height: 1, indent: AppSpacing.md),
                      RadioListTile<AppThemeMode>(
                        title: Text(l10n.themeSystemDefault),
                        value: AppThemeMode.system,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _AppearanceSection(),
            ],
          );
        },
      ),
    );
  }
}

/// The Appearance group (020, research Decision 14): the Liquid Glass switch
/// and, only while glass is ON, the transparency and intensity pickers and a
/// live preview. It selects just [GlassAppearance], so it alone rebuilds when
/// the glass preference changes.
class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SettingsCubit>();
    return BlocSelector<SettingsCubit, SettingsState, GlassAppearance>(
      selector: (state) => state.glassAppearance,
      builder: (context, glass) {
        return SettingsSection(
          icon: Icons.blur_on_outlined,
          title: l10n.appearanceSectionTitle,
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('settings_liquid_glass_switch'),
                title: Text(l10n.liquidGlassTitle),
                subtitle: Text(l10n.liquidGlassSubtitle),
                value: glass.enabled,
                onChanged: cubit.setGlassEnabled,
              ),
              AnimatedSize(
                duration: kThemeAnimationDuration,
                alignment: AlignmentDirectional.topCenter,
                child: glass.enabled
                    ? Column(
                        children: [
                          const Divider(height: 1, indent: AppSpacing.md),
                          GlassLevelSelector(
                            key: const Key('settings_glass_transparency'),
                            title: l10n.glassTransparencyTitle,
                            value: glass.transparency,
                            onChanged: cubit.setGlassTransparency,
                          ),
                          const Divider(height: 1, indent: AppSpacing.md),
                          GlassLevelSelector(
                            key: const Key('settings_glass_intensity'),
                            title: l10n.glassIntensityTitle,
                            value: glass.intensity,
                            onChanged: cubit.setGlassIntensity,
                          ),
                          const Padding(
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: GlassPreview(
                              key: Key('settings_glass_preview'),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        );
      },
    );
  }
}
