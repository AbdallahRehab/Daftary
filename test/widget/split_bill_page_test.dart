import 'package:daftary/core/di/injection.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/people/domain/entities/person.dart';
import 'package:daftary/features/people/domain/usecases/watch_active_people.dart';
import 'package:daftary/features/transactions/domain/usecases/split_bill.dart';
import 'package:daftary/features/transactions/presentation/pages/split_bill_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _People extends Mock implements WatchActivePeople {}

class _SplitBill extends Mock implements SplitBill {}

void main() {
  late _SplitBill split;

  setUpAll(() {
    registerFallbackValue(<String, Money>{});
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    final people = _People();
    when(people.call).thenAnswer(
      (_) => Stream.value(
        Right([
          for (final name in ['Mona', 'Omar'])
            Person(
              id: name,
              name: name,
              isArchived: false,
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
        ]),
      ),
    );
    split = _SplitBill();
    when(
      () => split(
        billId: any(named: 'billId'),
        shares: any(named: 'shares'),
        date: any(named: 'date'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    getIt
      ..registerSingleton<WatchActivePeople>(people)
      ..registerSingleton<SplitBill>(split);
  });
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SplitBillPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows each share and saves them, with the odd piaster on the '
      'user', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField).first, '100');
    await tester.tap(find.text('Mona'));
    await tester.tap(find.text('Omar'));
    await tester.pumpAndSettle();
    expect(find.text('33.33 EGP'), findsNWidgets(2));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final shares = verify(
      () => split(
        billId: any(named: 'billId'),
        shares: captureAny(named: 'shares'),
        date: any(named: 'date'),
        note: any(named: 'note'),
      ),
    ).captured.single;
    expect(shares, {
      'Mona': const Money.egp(3333),
      'Omar': const Money.egp(3333),
    });
  });

  testWidgets('saves nothing without an amount and a person', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Choose at least one person.'), findsOneWidget);
    verifyNever(
      () => split(
        billId: any(named: 'billId'),
        shares: any(named: 'shares'),
        date: any(named: 'date'),
        note: any(named: 'note'),
      ),
    );
  });
}
