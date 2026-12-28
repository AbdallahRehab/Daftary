import 'dart:async';

import 'package:daftary/core/di/injection.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/budgets/domain/entities/budget_month.dart';
import 'package:daftary/features/dashboard/presentation/pages/money_page.dart';
import 'package:daftary/features/finance/domain/entities/finance_entry_type.dart';
import 'package:daftary/features/finance/domain/entities/recurring_entry.dart';
import 'package:daftary/features/finance/domain/repositories/recurring_entries_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Recurring extends Mock implements RecurringEntriesRepository {}

void main() {
  late StreamController<List<RecurringEntry>> recurring;

  setUp(() {
    recurring = StreamController.broadcast();
    final repository = _Recurring();
    when(repository.watchAll).thenAnswer((_) => recurring.stream);
    getIt.registerSingleton<RecurringEntriesRepository>(repository);
  });
  tearDown(() async {
    await recurring.close();
    await getIt.reset();
  });

  RecurringEntry rent(DateTime next) => RecurringEntry(
    id: '$next',
    type: FinanceEntryType.expense,
    categoryId: 'seed_rent',
    amount: const Money.egp(300000),
    repeats: EntryRepeat.monthly,
    anchorDay: next.day,
    nextDate: next,
  );

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(800, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: MoneyPage.location,
      routes: [
        GoRoute(path: MoneyPage.location, builder: (_, _) => const MoneyPage()),
        for (final path in [
          '/finance',
          '/finance/reports',
          '/finance/recurring',
          '/gameya',
          '/budgets/:month',
          '/savings',
          '/bank-messages',
          '/ai-assistant/chat',
        ])
          GoRoute(
            path: path,
            builder: (_, state) =>
                Scaffold(appBar: AppBar(), body: Text('stub:${state.uri}')),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.delegate.load(locale);
  }

  testWidgets('every section opens its own screen', (tester) async {
    final l10n = await pump(tester);
    final targets = {
      l10n.financeTitle: '/finance',
      l10n.reportsTitle: '/finance/reports',
      l10n.recurringTitle: '/finance/recurring',
      l10n.gameyaTitle: '/gameya',
      l10n.budgetsTitle: '/budgets/${BudgetMonth.current()}',
      l10n.homeSavingsTitle: '/savings',
      l10n.smsImportSettingsTitle: '/bank-messages',
      l10n.aiAssistantTitle: '/ai-assistant/chat',
    };
    for (final MapEntry(key: title, value: location) in targets.entries) {
      await tester.tap(find.widgetWithText(ListTile, title));
      await tester.pumpAndSettle();
      expect(find.text('stub:$location'), findsOneWidget, reason: title);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('says how many recurring entries are due, and only then', (
    tester,
  ) async {
    await pump(tester);
    final now = DateTime.now();
    recurring.add([rent(DateTime(now.year, now.month, now.day + 1))]);
    await tester.pumpAndSettle();
    expect(find.textContaining('repeating'), findsNothing);

    recurring.add([
      rent(DateTime(now.year, now.month, now.day)),
      rent(DateTime(now.year, now.month - 1, now.day)),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('2 repeating entries are due'), findsOneWidget);
  });

  testWidgets('Arabic on a narrow phone does not overflow', (tester) async {
    final l10n = await pump(
      tester,
      locale: const Locale('ar'),
      size: const Size(320, 1600),
    );
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.moneyTabTitle), findsOneWidget);
  });
}
