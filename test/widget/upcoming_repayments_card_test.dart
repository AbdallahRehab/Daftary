import 'package:daftary/core/design_system/tokens.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/dashboard/presentation/widgets/upcoming_repayments_card.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/domain/entities/upcoming_repayment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  UpcomingRepayment item(
    String id, {
    TransactionDirection direction = TransactionDirection.given,
    int year = 2100,
  }) => UpcomingRepayment(
    transactionId: id,
    personId: 'person-$id',
    personName: 'Name $id',
    direction: direction,
    remaining: const Money.egp(50000),
    dueDate: DateTime(year, 11, 5),
  );

  Future<List<String>> pump(
    WidgetTester tester,
    List<UpcomingRepayment> items, {
    Locale locale = const Locale('en'),
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: UpcomingRepaymentsCard(
            repayments: items,
            onOpenPerson: opened.add,
          ),
        ),
      ),
    );
    return opened;
  }

  testWidgets('says who pays whom, marks the overdue one, opens the person', (
    tester,
  ) async {
    final opened = await pump(tester, [
      item('a', year: 2020),
      item('b', direction: TransactionDirection.received),
    ]);

    expect(find.text('Name a pays you'), findsOneWidget);
    expect(find.text('You pay Name b'), findsOneWidget);
    expect(find.text('500 EGP'), findsNWidgets(2));
    expect(find.textContaining('Overdue since'), findsOneWidget);

    await tester.tap(find.text('Name a pays you'));
    expect(opened, ['person-a']);
  });

  testWidgets('shows at most five, and fits a narrow Arabic phone', (
    tester,
  ) async {
    await pump(
      tester,
      [for (var i = 0; i < 7; i++) item('$i')],
      locale: const Locale('ar'),
      width: 320,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(ListTile), findsNWidgets(5));
  });
}
