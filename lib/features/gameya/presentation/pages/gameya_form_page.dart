import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/design_system/app_button.dart';
import '../../../../core/design_system/app_date_field.dart';
import '../../../../core/design_system/app_text_field.dart';
import '../../../../core/design_system/currency_picker.dart';
import '../../../../core/design_system/glass/app_glass_insets.dart';
import '../../../../core/design_system/glass/app_scaffold.dart';
import '../../../../core/design_system/glass/app_top_bar.dart';
import '../../../../core/design_system/tokens.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/money/currency_formatter.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/numeral_parser.dart';
import '../../domain/entities/gameya.dart';
import '../../domain/repositories/gameya_repository.dart';

/// Adds a gam'eya (024): name, installment, how many people, the user's
/// place in the order and the first payment.
class GameyaFormPage extends StatefulWidget {
  const GameyaFormPage({super.key});

  @override
  State<GameyaFormPage> createState() => _GameyaFormPageState();
}

class _GameyaFormPageState extends State<GameyaFormPage> {
  static const int _maxMembers = 60;

  /// One id for the life of the form, so a double tap saves one gam'eya.
  final String _id = const Uuid().v4();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _members = TextEditingController();
  final TextEditingController _turn = TextEditingController();
  Currency _currency = Currency.egp;
  GameyaRepeat _repeats = GameyaRepeat.monthly;
  DateTime _start = DateTime.now();
  bool _checked = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _members.dispose();
    _turn.dispose();
    super.dispose();
  }

  Money? get _installment {
    try {
      final money = CurrencyFormatter(
        currency: _currency,
      ).parse(NumeralParser.toWesternDigits(_amount.text));
      return money.isPositive ? money : null;
    } on FormatException {
      return null;
    }
  }

  static int? _number(TextEditingController controller) =>
      int.tryParse(NumeralParser.toWesternDigits(controller.text.trim()));

  int? get _memberCount => switch (_number(_members)) {
    final int count when count >= 2 && count <= _maxMembers => count,
    _ => null,
  };

  int? get _myTurn => switch (_number(_turn)) {
    final int turn when turn >= 1 && turn <= (_memberCount ?? 0) => turn,
    _ => null,
  };

  Future<void> _save() async {
    setState(() => _checked = true);
    final installment = _installment;
    final members = _memberCount;
    final turn = _myTurn;
    if (_saving ||
        _name.text.trim().isEmpty ||
        installment == null ||
        members == null ||
        turn == null) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final result = await getIt<GameyaRepository>().add(
      id: _id,
      name: _name.text,
      installment: installment,
      members: members,
      myTurn: turn,
      repeats: _repeats,
      startDate: _start,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    result.match(
      (failure) => messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.messageFor(failure)))),
      (_) => navigator.pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.md);
    void refresh(String _) {
      if (_checked) setState(() {});
    }

    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.gameyaAddAction)),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: l10n.gameyaNameLabel,
              controller: _name,
              maxLength: 60,
              errorText: _checked && _name.text.trim().isEmpty
                  ? l10n.nameRequiredError
                  : null,
              onChanged: refresh,
            ),
            gap,
            AppTextField(
              label: l10n.gameyaInstallmentLabel,
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: _checked && _installment == null
                  ? l10n.amountInvalidError
                  : null,
              onChanged: refresh,
            ),
            gap,
            CurrencyPicker(
              value: _currency,
              onChanged: (currency) => setState(() => _currency = currency),
            ),
            gap,
            AppTextField(
              label: l10n.gameyaMembersLabel,
              controller: _members,
              keyboardType: TextInputType.number,
              errorText: _checked && _memberCount == null
                  ? l10n.gameyaMembersError('$_maxMembers')
                  : null,
              onChanged: refresh,
            ),
            gap,
            AppTextField(
              label: l10n.gameyaTurnLabel,
              controller: _turn,
              keyboardType: TextInputType.number,
              errorText: _checked && _memberCount != null && _myTurn == null
                  ? l10n.gameyaTurnError('$_memberCount')
                  : null,
              onChanged: refresh,
            ),
            gap,
            SegmentedButton<GameyaRepeat>(
              segments: [
                ButtonSegment(
                  value: GameyaRepeat.monthly,
                  label: Text(l10n.repeatMonthly),
                ),
                ButtonSegment(
                  value: GameyaRepeat.weekly,
                  label: Text(l10n.repeatWeekly),
                ),
              ],
              selected: {_repeats},
              onSelectionChanged: (selection) =>
                  setState(() => _repeats = selection.first),
            ),
            gap,
            AppDateField(
              label: l10n.gameyaStartLabel,
              date: _start,
              onDateChanged: (date) => setState(() => _start = date),
              lastDate: DateTime(DateTime.now().year + 5),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.commonSave,
              isLoading: _saving,
              onPressed: () => unawaited(_save()),
            ),
          ],
        ),
      ),
    );
  }
}
