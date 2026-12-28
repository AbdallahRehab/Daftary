import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/presentation/person_statement_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  MoneyTransaction row(
    int day,
    Money amount,
    TransactionDirection direction, {
    TransactionKind kind = TransactionKind.initialExchange,
    bool counts = true,
    bool forgiven = false,
  }) => MoneyTransaction(
    id: 't$day',
    idempotencyKey: 'k$day',
    personId: 'p1',
    amount: amount,
    direction: direction,
    kind: kind,
    note: 'private note',
    date: DateTime(2026, 9, day),
    createdAt: DateTime(2026, 9, day),
    countsTowardBalance: counts,
    isForgiven: forgiven,
  );
  const given = TransactionDirection.given;
  const received = TransactionDirection.received;

  String statement(List<MoneyTransaction> history, {String locale = 'en'}) =>
      PersonStatement.of(
        l10n: lookupAppLocalizations(Locale(locale)),
        locale: locale,
        personName: 'Ahmed',
        history: history,
        asOf: DateTime(2026, 9, 30),
      ).toText().replaceAll(RegExp('[\\u2068\\u2069]'), '');

  test('lists the rows and what is left, without the private notes', () {
    final text = statement([
      row(3, const Money.egp(150000), given),
      row(8, const Money.egp(80000), received, kind: TransactionKind.repayment),
    ]);
    expect(text, contains('I gave you 1,500 EGP'));
    expect(text, contains('You gave me 800 EGP (Repayment)'));
    expect(text, endsWith('Left for you to pay: 700 EGP'));
    expect(text, isNot(contains('private note')));
  });

  test('leaves out rows that are not part of the balance', () {
    final text = statement([
      row(3, const Money.egp(150000), given),
      row(
        4,
        const Money.egp(99900),
        given,
        kind: TransactionKind.occasionContribution,
        counts: false,
      ),
    ]);
    expect(text, isNot(contains('999 EGP')));
    expect(text, endsWith('Left for you to pay: 1,500 EGP'));
  });

  test('each currency has its own closing line', () {
    final text = statement([
      row(1, const Money.egp(1000), given),
      row(2, const Money.fromMinorUnits(2000, Currency.usd), received),
    ]);
    expect(text, contains('Left for you to pay: 10 EGP'));
    expect(text, contains('Left for me to pay: 20 USD'));
    expect(text, isNot(contains('settled')));
  });

  test('settled, in Arabic', () {
    final text = statement([
      row(1, const Money.egp(1000), given),
      row(2, const Money.egp(1000), received),
    ], locale: 'ar');
    expect(text, contains('كشف حساب: Ahmed'));
    expect(text, endsWith('كده إحنا خالصين.'));
  });

  test('024: a forgiven amount is not called a payment', () {
    final lines = PersonStatement.of(
      l10n: lookupAppLocalizations(const Locale('en')),
      locale: 'en',
      personName: 'Ahmed',
      history: [
        row(1, const Money.egp(10000), given),
        row(
          2,
          const Money.egp(10000),
          TransactionDirection.received,
          kind: TransactionKind.repayment,
          forgiven: true,
        ),
      ],
      asOf: DateTime(2026, 9, 30),
    );
    expect(lines.lines.last.what, contains('I forgave you'));
    expect(lines.lines.last.what, isNot(contains('You gave me')));
    expect(lines.closing, ["We're all settled."]);
  });
}
