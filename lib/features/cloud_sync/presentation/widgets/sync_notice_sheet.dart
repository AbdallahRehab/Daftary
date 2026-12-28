import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/config/cloud_config.dart';
import '../../../../core/design_system/app_button.dart';
import '../../../../core/design_system/glass/app_modal_sheet.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../cubit/email_link_state.dart';
import '../cubit/sync_notice_cubit.dart';
import '../cubit/sync_notice_state.dart';
import 'email_link_sheet.dart';

/// What the user chose in the notice.
enum SyncNoticeAction { turnOn, keepLocal }

/// 021 T081: the one-time question that offers cloud backup. It says what is
/// uploaded, and that restoring on a new phone needs a linked email.
class SyncNoticeSheet extends StatelessWidget {
  const SyncNoticeSheet({super.key});

  static const turnOnKey = Key('sync_notice_turn_on');
  static const keepLocalKey = Key('sync_notice_keep_local');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.cloud_upload_outlined, size: 40, color: colors.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.syncNoticeTitle,
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.syncNoticeMessage,
              style: AppTypography.bodyMuted.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              key: turnOnKey,
              label: l10n.syncNoticeTurnOn,
              onPressed: () =>
                  Navigator.of(context).pop(SyncNoticeAction.turnOn),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppSecondaryButton(
              key: keepLocalKey,
              label: l10n.syncNoticeKeepLocal,
              onPressed: () =>
                  Navigator.of(context).pop(SyncNoticeAction.keepLocal),
            ),
          ],
        ),
      ),
    );
  }
}

/// 021 T081: shows [SyncNoticeSheet] once, after startup is ready (it lives
/// in the main shell, which mounts only then), and only when cloud sync is
/// configured and the question was never answered. Closing the sheet without
/// choosing keeps the data on this phone; Settings can change it later.
/// Turning backup on goes straight to linking an email, because an
/// anonymous copy cannot be restored on another phone.
class SyncNoticeHost extends StatefulWidget {
  const SyncNoticeHost({
    required this.child,
    super.key,
    this.configured,
    this.createCubit,
    this.linkEmail,
  });

  final Widget child;

  /// Defaults to [CloudConfig.isConfigured]; overridable for tests.
  final bool? configured;

  /// Defaults to the injected [SyncNoticeCubit].
  final SyncNoticeCubit Function()? createCubit;

  /// Defaults to [showEmailLinkSheet] in link mode.
  final Future<void> Function(BuildContext context)? linkEmail;

  @override
  State<SyncNoticeHost> createState() => _SyncNoticeHostState();
}

class _SyncNoticeHostState extends State<SyncNoticeHost> {
  SyncNoticeCubit? _cubit;
  StreamSubscription<SyncNoticeState>? _sub;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (!(widget.configured ?? CloudConfig.isConfigured)) return;
    final cubit = widget.createCubit?.call() ?? getIt<SyncNoticeCubit>();
    _cubit = cubit;
    _sub = cubit.stream.listen(_onState);
    unawaited(cubit.check());
  }

  void _onState(SyncNoticeState state) {
    if (_shown || state.visibility != SyncNoticeVisibility.show) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  Future<void> _show() async {
    if (!mounted) return;
    final action = await showAppModalSheet<SyncNoticeAction>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const SyncNoticeSheet(),
    );
    final turnOn = action == SyncNoticeAction.turnOn;
    final saved = await _cubit?.answer(enableBackup: turnOn) ?? false;
    if (!turnOn || !saved || !mounted) return;
    final linkEmail =
        widget.linkEmail ??
        (context) => showEmailLinkSheet(context, EmailLinkMode.link);
    await linkEmail(context);
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    unawaited(_cubit?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
