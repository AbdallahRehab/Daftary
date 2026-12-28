import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/features/budgets/domain/entities/budget_month.dart';
import 'package:daftary/features/dashboard/presentation/pages/money_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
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
        GoRoute(
          path: MoneyPage.location,
          builder: (_, _) => const MoneyPage(),
        ),
        for (final path in [
          '/finance',
          '/finance/reports',
          '/budgets/:month',
          '/savings',
          '/bank-messages',
          '/ai-assistant/chat',
        ])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(
              appBar: AppBar(),
              body: Text('stub:${state.uri}'),
            ),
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
