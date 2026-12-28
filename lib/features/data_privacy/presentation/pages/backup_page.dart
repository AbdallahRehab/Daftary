import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/app_button.dart';
import '../../../../core/design_system/app_text_field.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../domain/entities/backup_failures.dart';
import '../../domain/services/share_service.dart';
import '../cubit/backup_cubit.dart';

/// Settings → Backup file (024): a password-protected copy the user keeps
/// where they like, and the way back from it.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  static const String location = '/settings/backup';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<BackupCubit>(),
    child: const _BackupView(),
  );
}

class _BackupView extends StatefulWidget {
  const _BackupView();

  @override
  State<_BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends State<_BackupView> {
  static const int _minPassword = 8;

  final TextEditingController _password = TextEditingController();
  final TextEditingController _repeat = TextEditingController();
  String? _passwordError;
  String? _repeatError;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _create() {
    final l10n = AppLocalizations.of(context)!;
    final short = _password.text.length < _minPassword;
    final different = !short && _password.text != _repeat.text;
    setState(() {
      _passwordError = short ? l10n.backupPasswordTooShort : null;
      _repeatError = different ? l10n.backupPasswordMismatch : null;
    });
    if (short || different) return;
    FocusScope.of(context).unfocus();
    unawaited(context.read<BackupCubit>().create(_password.text));
  }

  Future<void> _restore() async {
    final cubit = context.read<BackupCubit>();
    final path = await cubit.pickFile();
    if (path == null || !mounted) return;
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _RestoreDialog(),
    );
    if (password == null || cubit.isClosed) return;
    await cubit.restore(path, password);
  }

  String _failureText(AppLocalizations l10n, Failure? failure) =>
      switch (failure) {
        BackupUnreadableFailure() => l10n.backupErrorUnreadable,
        BackupPasswordFailure() => l10n.backupErrorPassword,
        ShareFailure() => l10n.exportShareError,
        _ => l10n.messageFor(failure),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodyMuted.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return BlocConsumer<BackupCubit, BackupState>(
      listener: (context, state) {
        final text = switch (state.status) {
          BackupStatus.failure => _failureText(l10n, state.failure),
          BackupStatus.restored => l10n.backupRestored(
            '${state.restoredRecords}',
          ),
          _ => null,
        };
        if (state.status == BackupStatus.created) {
          _password.clear();
          _repeat.clear();
        }
        if (text == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      },
      builder: (context, state) => PopScope(
        // Leaving would not stop a restore, only hide how it ended.
        canPop: !state.isBusy,
        child: AppScaffold(
          appBar: AppTopBar(title: Text(l10n.backupTitle)),
          body: ListView(
            padding:
                const EdgeInsets.all(AppSpacing.md) +
                AppGlassInsets.of(context),
            children: [
              Text(l10n.backupCreateTitle, style: AppTypography.title),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.backupDescription, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: l10n.backupPasswordLabel,
                controller: _password,
                obscureText: true,
                errorText: _passwordError,
                enabled: !state.isBusy,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: l10n.backupPasswordRepeatLabel,
                controller: _repeat,
                obscureText: true,
                errorText: _repeatError,
                enabled: !state.isBusy,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.backupPasswordWarning, style: muted),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.backupCreateAction,
                icon: Icons.enhanced_encryption_outlined,
                isLoading: state.status == BackupStatus.creating,
                onPressed: state.isBusy ? null : _create,
              ),
              const Divider(height: AppSpacing.xl),
              Text(l10n.backupRestoreTitle, style: AppTypography.title),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.backupRestoreDescription, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              if (state.status == BackupStatus.restoring)
                Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.backupRestoring,
                  ),
                )
              else
                AppSecondaryButton(
                  label: l10n.backupRestoreAction,
                  onPressed: state.isBusy ? null : () => unawaited(_restore()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the backup's password and, in the same step, says what
/// restoring replaces.
class _RestoreDialog extends StatefulWidget {
  const _RestoreDialog();

  @override
  State<_RestoreDialog> createState() => _RestoreDialogState();
}

class _RestoreDialogState extends State<_RestoreDialog> {
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.backupRestoreConfirmTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.backupRestoreConfirmMessage),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l10n.backupPasswordLabel,
            controller: _password,
            obscureText: true,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        ValueListenableBuilder(
          valueListenable: _password,
          builder: (context, value, _) => TextButton(
            onPressed: value.text.isEmpty
                ? null
                : () => Navigator.of(context).pop(value.text),
            child: Text(
              l10n.backupRestoreConfirmAction,
              style: TextStyle(
                color: value.text.isEmpty
                    ? null
                    : Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
