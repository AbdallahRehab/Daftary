import 'dart:async';

import 'package:fpdart/fpdart.dart' show Either;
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
import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/money/currency_formatter.dart';
import '../../../../core/money/egp_formatter.dart';
import '../../../../core/money/money.dart';
import '../../../../core/money/numeral_parser.dart';
import '../../../people/domain/entities/person.dart';
import '../../../people/domain/usecases/watch_active_people.dart';
import '../../domain/services/split_evenly.dart';
import '../../domain/usecases/split_bill.dart';

/// Splits a bill the user paid evenly between people (024), and records what
/// each one now owes.
class SplitBillPage extends StatefulWidget {
  const SplitBillPage({super.key});

  static const String location = '/transactions/split';

  @override
  State<SplitBillPage> createState() => _SplitBillPageState();
}

class _SplitBillPageState extends State<SplitBillPage> {
  /// One id for the life of the form, so a retry never records a share
  /// twice.
  final String _billId = const Uuid().v4();
  final Stream<Either<Failure, List<Person>>> _people =
      getIt<WatchActivePeople>()();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  final Set<String> _selected = {};
  Currency _currency = Currency.egp;
  DateTime _date = DateTime.now();
  bool _includeMe = true;
  bool _checked = false;
  bool _saving = false;

  /// Something was saved: the shares are fixed from then on, or a retry
  /// could mix two different splits.
  bool _started = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Money? get _total {
    try {
      final money = CurrencyFormatter(
        currency: _currency,
      ).parse(NumeralParser.toWesternDigits(_amount.text));
      return money.isPositive ? money : null;
    } on FormatException {
      return null;
    }
  }

  /// What each selected person owes, or `null` until it can be worked out.
  /// The user's own share comes first, so the odd piasters are theirs.
  Map<String, Money>? get _shares {
    final total = _total;
    if (total == null || _selected.isEmpty) return null;
    final mine = _includeMe ? 1 : 0;
    final shares = splitEvenly(total, _selected.length + mine);
    // Too small to give everyone something.
    if (!shares.last.isPositive) return null;
    final people = _selected.toList();
    return {
      for (var i = 0; i < people.length; i++) people[i]: shares[i + mine],
    };
  }

  Future<void> _save() async {
    setState(() => _checked = true);
    final shares = _shares;
    if (_saving || shares == null) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _saving = true;
      _started = true;
    });
    final note = _note.text.trim();
    final result = await getIt<SplitBill>()(
      billId: _billId,
      shares: shares,
      date: _date,
      note: note.isEmpty ? null : note,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    messenger.hideCurrentSnackBar();
    result.match(
      (failure) => messenger.showSnackBar(
        SnackBar(content: Text(l10n.messageFor(failure))),
      ),
      (_) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.savedConfirmation)));
        navigator.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final money = EgpFormatter(locale: locale);
    final shares = _shares;
    const gap = SizedBox(height: AppSpacing.md);
    return AppScaffold(
      appBar: AppTopBar(title: Text(l10n.splitTitle)),
      body: ListView(
        padding:
            const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
        children: [
          Text(l10n.splitDescription, style: AppTypography.body),
          gap,
          AppTextField(
            label: l10n.splitTotalLabel,
            controller: _amount,
            enabled: !_started,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            // A total too small to give everyone a share is refused too.
            errorText:
                _checked &&
                    (_total == null ||
                        (_selected.isNotEmpty && shares == null))
                ? l10n.amountInvalidError
                : null,
            onChanged: (_) => setState(() {}),
          ),
          gap,
          IgnorePointer(
            ignoring: _started,
            child: CurrencyPicker(
              value: _currency,
              onChanged: (currency) => setState(() => _currency = currency),
            ),
          ),
          gap,
          AppDateField(
            label: l10n.dateLabel,
            date: _date,
            onDateChanged: (date) => setState(() => _date = date),
          ),
          gap,
          AppTextField(
            label: l10n.noteLabel,
            controller: _note,
            maxLength: 500,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.splitIncludeMe),
            value: _includeMe,
            onChanged: _started
                ? null
                : (value) => setState(() => _includeMe = value),
          ),
          const Divider(),
          Text(l10n.splitPeopleTitle, style: AppTypography.title),
          if (_checked && _selected.isEmpty)
            Text(
              l10n.splitPeopleRequired,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          StreamBuilder(
            stream: _people,
            builder: (context, snapshot) {
              final result = snapshot.data;
              if (result == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return result.match(
                (failure) => Text(l10n.messageFor(failure)),
                (people) => people.isEmpty
                    ? Text(l10n.splitNoPeople)
                    : Column(
                        children: [
                          for (final person in people)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(person.name),
                              secondary: switch (shares?[person.id]) {
                                final share? => Text(
                                  money.formatWithSymbol(share),
                                ),
                                null => null,
                              },
                              value: _selected.contains(person.id),
                              onChanged: _started
                                  ? null
                                  : (value) => setState(
                                      () => value ?? false
                                          ? _selected.add(person.id)
                                          : _selected.remove(person.id),
                                    ),
                            ),
                        ],
                      ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.commonSave,
            isLoading: _saving,
            onPressed: () => unawaited(_save()),
          ),
        ],
      ),
    );
  }
}
