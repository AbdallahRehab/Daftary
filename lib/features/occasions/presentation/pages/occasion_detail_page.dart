import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/app_confirm_dialog.dart';
import '../../../../core/design_system/app_empty_view.dart';
import '../../../../core/design_system/glass/app_fab.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_modal_sheet.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/media/attachment_picker_service.dart';
import '../cubit/occasion_detail_cubit.dart';
import '../cubit/occasion_detail_state.dart';
import '../widgets/occasion_attachment_gallery.dart';
import '../widgets/occasion_totals_card.dart';
import '../widgets/occasion_type_chip.dart';
import '../widgets/participant_row.dart';
import '../widgets/settlement_status_badge.dart';

/// One occasion in full: its totals and settlement status (FR-007/FR-008),
/// its participant list (FR-016), and its photos (FR-017).
///
/// 021: live — a participant added or edited on its form, a contribution
/// changed from the person's own profile, a rate change, or any of these
/// applied by sync reaches the open page with no reload (FR-031).
class OccasionDetailPage extends StatelessWidget {
  const OccasionDetailPage({required this.occasionId, super.key});

  final String occasionId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OccasionDetailCubit>()..subscribe(occasionId),
      child: const _OccasionDetailView(),
    );
  }
}

class _OccasionDetailView extends StatelessWidget {
  const _OccasionDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<OccasionDetailCubit, OccasionDetailState>(
      listener: (context, state) {
        if (state.isDeleted) {
          // Only while this page is on top: when the occasion was deleted
          // from its edit screen, that screen pops first and the edit
          // action below then closes this page too.
          if (ModalRoute.of(context)?.isCurrent ?? true) context.pop(true);
          return;
        }
        final attachmentFailure = state.attachmentFailure;
        if (attachmentFailure != null) {
          _explainAttachmentFailure(context, l10n, attachmentFailure);
          context.read<OccasionDetailCubit>().attachmentFailureShown();
        }
        final failure = state.failure;
        if (failure != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<OccasionDetailCubit>();
        final detail = state.detail;

        if (state.isLoading && detail == null) {
          return const AppScaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (detail == null) {
          return AppScaffold(
            appBar: const AppTopBar(),
            body: AppEmptyView(
              icon: Icons.error_outline,
              title: l10n.occasionsEmptyTitle,
              message: state.failure?.message ?? l10n.occasionsEmptyMessage,
            ),
          );
        }

        final occasion = detail.occasion;
        return AppScaffold(
          appBar: AppTopBar(
            title: Text(occasion.name),
            actions: [
              IconButton(
                tooltip: l10n.occasionEditAction,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final changed = await context.push<bool>(
                    '/occasions/${occasion.id}/edit',
                  );
                  if (!context.mounted) return;
                  // The edit screen owns archive and delete too, so a
                  // `true` here may mean this occasion no longer exists.
                  if (changed ?? false) {
                    context.pop(true);
                  }
                },
              ),
            ],
          ),
          floatingActionButton: AppFab.extended(
            onPressed: () =>
                context.push('/occasions/${occasion.id}/participants/new'),
            icon: const Icon(Icons.person_add_alt),
            label: Text(l10n.occasionAddParticipantAction),
          ),
          // Builder: the glass insets are read below the scaffold, where
          // they include the bars the body extends behind.
          body: Builder(
            builder: (context) => RefreshIndicator(
              onRefresh: cubit.resubscribe,
              child: ListView(
                padding:
                    const EdgeInsets.only(bottom: AppSpacing.xxl * 2) +
                    AppGlassInsets.of(context),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            OccasionTypeChip(type: occasion.type),
                            // A blocked summary (018) has no known settlement.
                            if (!detail.summary.isBlocked) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: SettlementStatusBadge(
                                  status: detail.summary.settlementStatus,
                                  outstanding: detail.summary.outstanding,
                                  dense: true,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        OccasionTotalsCard(summary: detail.summary),
                        if (occasion.notes != null &&
                            occasion.notes!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(occasion.notes!, style: AppTypography.body),
                        ],
                      ],
                    ),
                  ),
                  _SectionHeader(title: l10n.occasionParticipantsHeader),
                  if (!state.hasParticipants)
                    AppEmptyView(
                      icon: Icons.group_outlined,
                      title: l10n.occasionParticipantsEmptyTitle,
                      message: l10n.occasionParticipantsEmptyMessage,
                    )
                  else
                    for (final row in detail.participants)
                      ParticipantRow(
                        row: row,
                        onTap: () => context.push(
                          '/occasions/${occasion.id}/participants/'
                          '${row.transactionId}/edit',
                        ),
                        onRemove: () => _removeParticipant(
                          context,
                          l10n,
                          row.transactionId,
                        ),
                      ),
                  _SectionHeader(
                    title: l10n.occasionAttachmentsHeader,
                    action: TextButton.icon(
                      onPressed: state.isAttachmentBusy
                          ? null
                          : () => _chooseAttachmentSource(context, l10n, cubit),
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(l10n.occasionAttachPhotoAction),
                    ),
                  ),
                  if (detail.attachments.isEmpty)
                    AppEmptyView(
                      icon: Icons.photo_library_outlined,
                      title: l10n.occasionAttachmentsEmptyTitle,
                      message: l10n.occasionAttachmentsEmptyMessage,
                    )
                  else
                    OccasionAttachmentGallery(
                      attachments: detail.attachments,
                      onRemove: (attachment) =>
                          cubit.removeAttachment(attachment.id),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _removeParticipant(
    BuildContext context,
    AppLocalizations l10n,
    String transactionId,
  ) async {
    final cubit = context.read<OccasionDetailCubit>();
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.occasionRemoveParticipantConfirmTitle,
      message: l10n.occasionRemoveParticipantConfirmMessage,
      confirmLabel: l10n.occasionRemoveParticipantAction,
      isDestructive: true,
    );
    if (confirmed) await cubit.removeParticipant(transactionId);
  }

  Future<void> _chooseAttachmentSource(
    BuildContext context,
    AppLocalizations l10n,
    OccasionDetailCubit cubit,
  ) async {
    final fromCamera = await showAppModalSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.occasionAttachFromCameraAction),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.occasionAttachFromGalleryAction),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    );
    if (fromCamera == null) return;
    await (fromCamera ? cubit.attachFromCamera() : cubit.attachFromGallery());
  }

  /// A denied permission gets a dialog rather than a snackbar: it is the one
  /// attachment outcome the user has to go elsewhere to fix, and the
  /// occasion stays entirely usable without the photo (FR-017 Edge Cases).
  void _explainAttachmentFailure(
    BuildContext context,
    AppLocalizations l10n,
    Failure failure,
  ) {
    if (failure is! PermissionDeniedFailure) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message)));
      return;
    }
    // The message names the camera specifically when that is what was
    // refused, because "allow access" is a different switch in Settings.
    final isCamera = failure.message.toLowerCase().contains('camera');
    unawaited(
      showAppConfirmDialog(
        context,
        title: isCamera
            ? l10n.occasionCameraPermissionDeniedTitle
            : l10n.occasionPhotoLibraryPermissionDeniedTitle,
        message: isCamera
            ? l10n.occasionCameraPermissionDeniedMessage
            : l10n.occasionPhotoLibraryPermissionDeniedMessage,
        confirmLabel: l10n.occasionOpenSettingsAction,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        end: AppSpacing.sm,
        top: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.title)),
          ?action,
        ],
      ),
    );
  }
}
