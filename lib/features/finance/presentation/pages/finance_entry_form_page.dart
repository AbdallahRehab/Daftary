import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/app_button.dart';
import '../../../../core/design_system/app_confirm_dialog.dart';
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
import '../../domain/entities/finance_entry_type.dart';
import '../../domain/entities/recurring_entry.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/repositories/recurring_entries_repository.dart';
import '../cubit/finance_entry_form_cubit.dart';
import '../cubit/finance_entry_form_state.dart';
import '../widgets/category_picker_field.dart';

/// Record (or correct) one income or expense entry: direction, amount,
/// category, date, and an optional note (FR-001/FR-002, and edit mode for
/// FR-019).
class FinanceEntryFormPage extends StatelessWidget {
  const FinanceEntryFormPage({
    super.key,
    this.initialType = FinanceEntryType.expense,
    this.editingEntryId,
  });

  /// Which direction the form opens on — the Add Expense and Add Income
  /// entry points are the same form, differing only here (T031).
  final FinanceEntryType initialType;

  /// When provided, the form opens in edit mode prefilled from that entry.
  final String? editingEntryId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<FinanceEntryFormCubit>();
        final entryId = editingEntryId;
        if (entryId != null) {
          unawaited(_loadForEdit(cubit, entryId));
        } else {
          unawaited(cubit.initialize(type: initialType));
        }
        return cubit;
      },
      child: const _FinanceEntryFormView(),
    );
  }

  /// Resolves the entry and its category before handing both to the cubit.
  /// The category is fetched by id rather than taken from the picker's
  /// active-only set precisely because it may since have been archived,
  /// which must not stop the entry that uses it from being edited (FR-011).
  static Future<void> _loadForEdit(
    FinanceEntryFormCubit cubit,
    String entryId,
  ) async {
    final entryResult = await getIt<FinanceRepository>().getEntryById(entryId);
    await entryResult.match((_) async {}, (entry) async {
      final categoryResult = await getIt<CategoryRepository>().getCategoryById(
        entry.categoryId,
      );
      categoryResult.match(
        (_) {},
        (category) => cubit.loadForEdit(entry, category),
      );
    });
  }
}

class _FinanceEntryFormView extends StatefulWidget {
  const _FinanceEntryFormView();

  @override
  State<_FinanceEntryFormView> createState() => _FinanceEntryFormViewState();
}

class _FinanceEntryFormViewState extends State<_FinanceEntryFormView> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  /// 024: set when a new entry should come round again. Null = once.
  EntryRepeat? _repeats;

  Future<void> _finish(FinanceEntryFormState state) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final saved = state.savedEntry;
    final repeats = _repeats;
    var message = l10n.savedConfirmation;
    if (saved != null && repeats != null) {
      final result = await getIt<RecurringEntriesRepository>().repeat(
        saved,
        repeats,
      );
      // The entry itself is recorded either way; say which part is missing.
      if (result.isLeft()) message = l10n.recurringSaveFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (navigator.mounted) navigator.pop(saved);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Edit mode prefills asynchronously (the entry is read after the form is
  /// already on screen), so the controllers are synced from state rather
  /// than seeded once at construction — and only when the text actually
  /// differs, so the caret is never moved out from under the user.
  void _syncControllers(FinanceEntryFormState state) {
    if (_amountController.text != state.amountInput) {
      _amountController.text = state.amountInput;
    }
    final note = state.note ?? '';
    if (_noteController.text != note) {
      _noteController.text = note;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      appBar: AppTopBar(
        title:
            BlocSelector<FinanceEntryFormCubit, FinanceEntryFormState, String>(
              selector: (state) => state.isEditMode
                  ? l10n.financeEntryFormEditTitle
                  : state.type == FinanceEntryType.income
                  ? l10n.financeEntryFormIncomeTitle
                  : l10n.financeEntryFormExpenseTitle,
              builder: (context, title) => Text(title),
            ),
      ),
      body: BlocListener<FinanceEntryFormCubit, FinanceEntryFormState>(
        // 022 E3: confirm a currency change made while editing.
        listenWhen: (previous, current) =>
            previous.pendingCurrency != current.pendingCurrency &&
            current.pendingCurrency != null,
        listener: _confirmCurrencyChange,
        child: _buildForm(context, l10n),
      ),
    );
  }

  Future<void> _confirmCurrencyChange(
    BuildContext context,
    FinanceEntryFormState state,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FinanceEntryFormCubit>();
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.editCurrencyConfirmTitle,
      message: l10n.editCurrencyConfirmMessage(
        state.amountInput,
        state.currency.code,
        state.pendingCurrency!.code,
      ),
      confirmLabel: l10n.commonConfirm,
      cancelLabel: l10n.commonCancel,
    );
    if (cubit.isClosed) return;
    if (confirmed) {
      cubit.confirmCurrencyChange();
    } else {
      cubit.cancelCurrencyChange();
    }
  }

  /// 022 Q4: turning a saved expense into income (or back) moves the net by
  /// twice the amount, so an edit asks first. The entry's change history
  /// records it either way.
  Future<void> _changeType(
    BuildContext context,
    FinanceEntryFormState state,
    FinanceEntryType type,
  ) async {
    final cubit = context.read<FinanceEntryFormCubit>();
    if (state.isEditMode && type != state.type) {
      final l10n = AppLocalizations.of(context)!;
      final toIncome = type == FinanceEntryType.income;
      final confirmed = await showAppConfirmDialog(
        context,
        title: l10n.editTypeConfirmTitle,
        message: toIncome
            ? l10n.editTypeConfirmToIncome
            : l10n.editTypeConfirmToExpense,
        confirmLabel: l10n.commonConfirm,
        cancelLabel: l10n.commonCancel,
      );
      if (!confirmed || cubit.isClosed) return;
    }
    await cubit.typeChanged(type);
  }

  Widget _buildForm(BuildContext context, AppLocalizations l10n) {
    return BlocConsumer<FinanceEntryFormCubit, FinanceEntryFormState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.amountInput != current.amountInput ||
          previous.note != current.note,
      listener: (context, state) {
        _syncControllers(state);
        if (state.status == FinanceEntryFormStatus.success) {
          unawaited(_finish(state));
        } else if (state.status == FinanceEntryFormStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.messageFor(state.failure))),
            );
        }
      },
      builder: (context, state) {
        final cubit = context.read<FinanceEntryFormCubit>();
        return SingleChildScrollView(
          padding:
              const EdgeInsets.all(AppSpacing.md) + AppGlassInsets.of(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<FinanceEntryType>(
                segments: [
                  ButtonSegment(
                    value: FinanceEntryType.expense,
                    label: Text(l10n.financeTypeExpense),
                    icon: const Icon(Icons.north_east, size: 16),
                  ),
                  ButtonSegment(
                    value: FinanceEntryType.income,
                    label: Text(l10n.financeTypeIncome),
                    icon: const Icon(Icons.south_west, size: 16),
                  ),
                ],
                selected: {state.type},
                onSelectionChanged: (selection) =>
                    unawaited(_changeType(context, state, selection.first)),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: l10n.amountLabel,
                controller: _amountController,
                // Arabic-Indic digits are normalized on parse
                // (`NumeralParser`), so both numeral systems are typeable
                // here (FR-024).
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: state.amountInvalid ? l10n.amountInvalidError : null,
                onChanged: cubit.amountChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              // 018 FR-003: defaults to the primary currency (new entry)
              // or the entry's own currency (edit), both resolved by the
              // cubit. Keyed on the value because the dropdown only reads
              // its initial value once, and the default arrives async.
              CurrencyPicker(
                key: ValueKey(
                  'finance_entry_currency_${state.currency.code}'
                  '_${state.pendingCurrency?.code}',
                ),
                value: state.currency,
                onChanged: cubit.currencyChanged,
              ),
              const SizedBox(height: AppSpacing.md),
              AppDateField(
                label: l10n.dateLabel,
                date: state.date,
                onDateChanged: cubit.dateChanged,
                // Future dates are accepted as planned/scheduled entries
                // (FR-001).
                lastDate: DateTime(DateTime.now().year + 5),
              ),
              const SizedBox(height: AppSpacing.md),
              CategoryPickerField(
                categories: state.categories,
                type: state.type,
                selectedCategoryId: state.selectedCategoryId,
                isLoading: state.isLoadingCategories,
                errorText: state.categorySelectionRequired
                    ? l10n.financeCategoryRequiredError
                    : null,
                onCategorySelected: cubit.categorySelected,
                onManageCategories: () => context.push('/finance/categories'),
              ),
              const SizedBox(height: AppSpacing.md),
              if (!state.isEditMode) ...[
                DropdownButtonFormField<EntryRepeat?>(
                  initialValue: _repeats,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.repeatLabel),
                  items: [
                    DropdownMenuItem<EntryRepeat?>(
                      child: Text(l10n.repeatNever),
                    ),
                    DropdownMenuItem<EntryRepeat?>(
                      value: EntryRepeat.weekly,
                      child: Text(l10n.repeatWeekly),
                    ),
                    DropdownMenuItem<EntryRepeat?>(
                      value: EntryRepeat.monthly,
                      child: Text(l10n.repeatMonthly),
                    ),
                  ],
                  onChanged: (repeats) => setState(() => _repeats = repeats),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppTextField(
                label: l10n.noteLabel,
                maxLength: 500,
                controller: _noteController,
                maxLines: 3,
                onChanged: cubit.noteChanged,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.commonSave,
                isLoading: state.isSubmitting,
                onPressed: cubit.submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
