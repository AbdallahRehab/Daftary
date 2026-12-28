import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../data_privacy/domain/services/export_directory_provider.dart';
import '../../../data_privacy/domain/services/share_service.dart';
import '../person_statement_text.dart';
import '../widgets/statement_card.dart';

/// Shows a person's statement exactly as it will be sent, then sends it as
/// a picture or as text (024).
class StatementPage extends StatefulWidget {
  const StatementPage({required this.statement, super.key});

  final PersonStatement statement;

  @override
  State<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends State<StatementPage> {
  static const double _maxPixelHeight = 8000;

  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

  Future<void> _send(Future<bool> Function() share) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var sent = false;
    try {
      sent = await share();
    } on Exception {
      // Reported below, like a share sheet that did not open.
    }
    if (mounted) setState(() => _busy = false);
    if (!sent) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.statementShareFailed)));
    }
  }

  Future<bool> _shareText() async => (await getIt<ShareService>().shareText(
    text: widget.statement.toText(),
  )).isRight();

  Future<bool> _shareImage() async {
    final boundary =
        _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    // A tall picture is drawn less finely: phones refuse to draw one taller
    // than their graphics limit.
    final image = await boundary.toImage(
      pixelRatio: math.min(3, _maxPixelHeight / boundary.size.height),
    );
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final directory = await getIt<ExportDirectoryProvider>().resolve();
      // One file name, so statements never pile up in the cache.
      final file = File(p.join(directory.path, 'statement.png'));
      await file.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      return (await getIt<ShareService>().shareFile(
        filePath: file.path,
      )).isRight();
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.statementPageTitle)),
      body: ListView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        children: [
          FilledButton.icon(
            onPressed: _busy ? null : () => _send(_shareImage),
            icon: const Icon(Icons.image_outlined),
            label: Text(l10n.statementShareImageAction),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _send(_shareText),
            icon: const Icon(Icons.notes_outlined),
            label: Text(l10n.statementShareTextAction),
          ),
          const SizedBox(height: AppSpacing.md),
          // Scaled down on a phone narrower than the picture; the picture
          // itself is taken at its own size.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: RepaintBoundary(
              key: _cardKey,
              child: StatementCard(statement: widget.statement),
            ),
          ),
        ],
      ),
    );
  }
}
