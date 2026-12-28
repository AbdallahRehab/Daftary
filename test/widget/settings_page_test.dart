import 'package:bloc_test/bloc_test.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/features/settings/domain/entities/app_language.dart';
import 'package:daftary/features/settings/domain/entities/app_theme_mode.dart';
import 'package:daftary/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:daftary/features/settings/presentation/cubit/settings_state.dart';
import 'package:daftary/features/settings/presentation/pages/appearance_settings_page.dart';
import 'package:daftary/features/settings/presentation/pages/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';

class MockSettingsCubit extends MockCubit<SettingsState>
    implements SettingsCubit {}

void main() {
  late MockSettingsCubit cubit;

  setUpAll(() {
    registerFallbackValue(AppLanguage.english);
    registerFallbackValue(AppThemeMode.system);
  });

  setUp(() {
    cubit = MockSettingsCubit();
    when(() => cubit.changeLanguage(any())).thenAnswer((_) async {});
    when(() => cubit.changeThemeMode(any())).thenAnswer((_) async {});
  });

  Widget wrap([Widget page = const SettingsPage()]) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<SettingsCubit>.value(
        value: cubit,
        child: page,
      ),
    );
  }

  testWidgets(
    'selecting Arabic invokes SettingsCubit.changeLanguage(AppLanguage.arabic)',
    (tester) async {
      when(
        () => cubit.state,
      ).thenReturn(const SettingsState(language: AppLanguage.english));
      await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Arabic'));
      await tester.pumpAndSettle();

      verify(() => cubit.changeLanguage(AppLanguage.arabic)).called(1);
    },
  );

  testWidgets(
    'selecting English invokes SettingsCubit.changeLanguage(AppLanguage.english)',
    (tester) async {
      when(
        () => cubit.state,
      ).thenReturn(const SettingsState(language: AppLanguage.arabic));
      await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      verify(() => cubit.changeLanguage(AppLanguage.english)).called(1);
    },
  );

  testWidgets(
    'selecting Dark invokes SettingsCubit.changeThemeMode(AppThemeMode.dark)',
    (tester) async {
      when(
        () => cubit.state,
      ).thenReturn(const SettingsState(themeMode: AppThemeMode.light));
      await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      verify(() => cubit.changeThemeMode(AppThemeMode.dark)).called(1);
    },
  );

  testWidgets(
    'selecting Light invokes SettingsCubit.changeThemeMode(AppThemeMode.light)',
    (tester) async {
      when(
        () => cubit.state,
      ).thenReturn(const SettingsState(themeMode: AppThemeMode.dark));
      await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      verify(() => cubit.changeThemeMode(AppThemeMode.light)).called(1);
    },
  );

  testWidgets('selecting System default invokes '
      'SettingsCubit.changeThemeMode(AppThemeMode.system)', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const SettingsState(themeMode: AppThemeMode.dark));
    await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();

    verify(() => cubit.changeThemeMode(AppThemeMode.system)).called(1);
  });

  testWidgets('"Same as device" clears the chosen language', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const SettingsState(language: AppLanguage.arabic));
    await tester.pumpWidget(wrap(const AppearanceSettingsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Same as device'));
    await tester.pumpAndSettle();

    verify(() => cubit.changeLanguage(null)).called(1);
  });

  testWidgets('groups the settings, safety of the records first', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    final tops = [
      for (final title in [
        'Your data',
        'Security',
        'Money and reminders',
        'Look and language',
        'Help',
        'Danger zone',
      ])
        tester.getTopLeft(find.text(title)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    // The language, theme and glass pickers are on their own screen.
    expect(find.text('Dark'), findsNothing);
  });

  testWidgets('shows the Currency entry (018) with its subtitle', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const SettingsState());
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    final entry = find.byKey(const Key('settings_currency_entry'));
    await tester.scrollUntilVisible(entry, 100);
    expect(entry, findsOneWidget);
    expect(find.text('Primary currency and exchange rates'), findsOneWidget);
  });

  testWidgets('shows the "Cloud backup & sync" entry (021)', (tester) async {
    when(() => cubit.state).thenReturn(const SettingsState());
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_sync_entry')),
      200,
    );
    expect(find.text('Cloud backup & sync'), findsWidgets);
    // This test build has no cloud configuration.
    expect(
      find.text("Cloud backup isn't available in this version."),
      findsOne,
    );
  });

  group('Your data / Danger zone (013)', () {
    /// `/settings` with placeholder `export` / `delete-data` children, the
    /// same shape as the real Settings branch.
    Widget wrapWithRouter() {
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/settings',
            builder: (_, _) => BlocProvider<SettingsCubit>.value(
              value: cubit,
              child: const SettingsPage(),
            ),
            routes: [
              GoRoute(
                path: 'export',
                builder: (_, _) =>
                    const Scaffold(body: Text('EXPORT_PLACEHOLDER')),
              ),
              GoRoute(
                path: 'security',
                builder: (_, _) =>
                    const Scaffold(body: Text('SECURITY_PLACEHOLDER')),
              ),
              GoRoute(
                path: 'delete-data',
                builder: (_, _) =>
                    const Scaffold(body: Text('DELETE_PLACEHOLDER')),
              ),
            ],
          ),
        ],
      );
      return MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      );
    }

    setUp(() => when(() => cubit.state).thenReturn(const SettingsState()));

    testWidgets('shows both sections', (tester) async {
      await tester.pumpWidget(wrapWithRouter());
      await tester.pumpAndSettle();

      expect(find.text('Your data'), findsOneWidget);
      expect(find.text('Export my data'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Delete my data'), 100);
      expect(find.text('Danger zone'), findsOneWidget);
      expect(
        find.text('Permanently erase everything stored in Daftary'),
        findsOneWidget,
      );
    });

    testWidgets('"Export my data" opens /settings/export', (tester) async {
      await tester.pumpWidget(wrapWithRouter());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Export my data'), 100);
      await tester.ensureVisible(find.text('Export my data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export my data'));
      await tester.pumpAndSettle();

      expect(find.text('EXPORT_PLACEHOLDER'), findsOneWidget);
    });

    testWidgets('"Delete my data" opens /settings/delete-data', (tester) async {
      await tester.pumpWidget(wrapWithRouter());
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Delete my data'), 100);
      await tester.ensureVisible(find.text('Delete my data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete my data'));
      await tester.pumpAndSettle();

      expect(find.text('DELETE_PLACEHOLDER'), findsOneWidget);
    });
  });

  group('Security (015)', () {
    Widget wrapWithRouter() {
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/settings',
            builder: (_, _) => BlocProvider<SettingsCubit>.value(
              value: cubit,
              child: const SettingsPage(),
            ),
            routes: [
              GoRoute(
                path: 'security',
                builder: (_, _) =>
                    const Scaffold(body: Text('SECURITY_PLACEHOLDER')),
              ),
            ],
          ),
        ],
      );
      return MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      );
    }

    setUp(() => when(() => cubit.state).thenReturn(const SettingsState()));

    testWidgets('the Security entry opens /settings/security', (tester) async {
      await tester.pumpWidget(wrapWithRouter());
      await tester.pumpAndSettle();

      final entry = find.text('App lock');
      await tester.scrollUntilVisible(entry, 100);
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      expect(find.text('Security'), findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();

      expect(find.text('SECURITY_PLACEHOLDER'), findsOneWidget);
    });
  });
}
