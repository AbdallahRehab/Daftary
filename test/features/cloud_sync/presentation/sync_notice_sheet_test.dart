import 'package:daftary/core/design_system/tokens.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/features/cloud_sync/domain/usecases/set_sync_enabled.dart';
import 'package:daftary/features/cloud_sync/domain/usecases/watch_sync_status.dart';
import 'package:daftary/features/cloud_sync/presentation/cubit/sync_notice_cubit.dart';
import 'package:daftary/features/cloud_sync/presentation/widgets/sync_notice_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'cubit/_fakes.dart';

/// 021 T081: the one-time sync notice.
void main() {
  late MockCloudSyncRepository repository;
  late bool noticeShown;
  late int linkEmailCalls;

  setUp(() {
    noticeShown = false;
    linkEmailCalls = 0;
    repository = MockCloudSyncRepository();
    when(
      () => repository.watchStatus(),
    ).thenAnswer((_) => Stream.value(syncStatus(noticeShown: noticeShown)));
    when(() => repository.setEnabled(any())).thenAnswer((_) async {
      noticeShown = true;
      return const Right(unit);
    });
  });

  Widget app({bool configured = true, String locale = 'en'}) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => SyncNoticeHost(
            configured: configured,
            createCubit: () => SyncNoticeCubit(
              WatchSyncStatus(repository),
              SetSyncEnabled(repository),
            ),
            linkEmail: (_) async => linkEmailCalls++,
            child: const Scaffold(body: Text('home')),
          ),
        ),
      ],
    );
    return MaterialApp.router(
      theme: buildLightTheme(),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    );
  }

  for (final locale in ['en', 'ar']) {
    testWidgets('shown once, then never again ($locale)', (tester) async {
      final l10n = lookupAppLocalizations(Locale(locale));
      await tester.pumpWidget(app(locale: locale));
      await tester.pumpAndSettle();
      expect(find.byType(SyncNoticeSheet), findsOne);
      expect(find.text(l10n.syncNoticeTitle), findsOne);

      await tester.tap(find.byKey(SyncNoticeSheet.keepLocalKey));
      await tester.pumpAndSettle();
      expect(find.byType(SyncNoticeSheet), findsNothing);
      verify(() => repository.setEnabled(false)).called(1);
      expect(linkEmailCalls, 0);

      // The next launch.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(locale: locale));
      await tester.pumpAndSettle();
      expect(find.byType(SyncNoticeSheet), findsNothing);
      verifyNever(() => repository.setEnabled(any()));
    });
  }

  testWidgets('closing the sheet without choosing never turns backup on', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10)); // the barrier
    await tester.pumpAndSettle();
    expect(find.byType(SyncNoticeSheet), findsNothing);
    verify(() => repository.setEnabled(false)).called(1);
    expect(linkEmailCalls, 0);
  });

  testWidgets('"Turn on backup" enables sync and asks for an email', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SyncNoticeSheet.turnOnKey));
    await tester.pumpAndSettle();
    verify(() => repository.setEnabled(true)).called(1);
    expect(linkEmailCalls, 1);
  });

  testWidgets('never shown when cloud sync is not configured', (tester) async {
    await tester.pumpWidget(app(configured: false));
    await tester.pumpAndSettle();
    expect(find.byType(SyncNoticeSheet), findsNothing);
    verifyNever(() => repository.watchStatus());
  });

  testWidgets('never shown when the build has no cloud (status unavailable)', (
    tester,
  ) async {
    when(() => repository.watchStatus()).thenAnswer(
      (_) => Stream.value(syncStatus(noticeShown: false, available: false)),
    );
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.byType(SyncNoticeSheet), findsNothing);
  });
}
