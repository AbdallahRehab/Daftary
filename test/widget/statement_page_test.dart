import 'package:daftary/core/di/injection.dart';
import 'package:daftary/core/error/failure.dart';
import 'package:daftary/core/l10n/app_localizations.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/data_privacy/domain/services/share_service.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/presentation/pages/statement_page.dart';
import 'package:daftary/features/transactions/presentation/person_statement_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingShare implements ShareService {
  final List<String> texts = [];
  bool fails = false;

  @override
  Future<Either<Failure, Unit>> shareText({
    required String text,
    String? subject,
  }) async {
    texts.add(text);
    return fails ? const Left(ShareFailure('x')) : const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> shareFile({
    required String filePath,
    String? subject,
  }) => throw UnimplementedError();
}

void main() {
  late _RecordingShare share;

  setUpAll(initializeDateFormatting);
  setUp(() => getIt.registerSingleton<ShareService>(share = _RecordingShare()));
  tearDown(() => getIt.reset());

  Future<PersonStatement> pump(
    WidgetTester tester, {
    int rows = 2,
    String locale = 'en',
    double width = 400,
  }) async {
    tester.view.physicalSize = Size(width, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final statement = PersonStatement.of(
      l10n: lookupAppLocalizations(Locale(locale)),
      locale: locale,
      personName: 'Ahmed',
      history: [
        for (var i = 0; i < rows; i++)
          MoneyTransaction(
            id: '$i',
            idempotencyKey: '$i',
            personId: 'p1',
            amount: Money.egp((i + 1) * 100),
            direction: TransactionDirection.given,
            kind: TransactionKind.initialExchange,
            note: 'private note',
            date: DateTime(2026, 9),
            createdAt: DateTime(2026, 9),
          ),
      ],
      asOf: DateTime(2026, 9, 30),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StatementPage(statement: statement),
      ),
    );
    await tester.pumpAndSettle();
    return statement;
  }

  testWidgets('shows what will be sent, without private notes, and sends it '
      'as text', (tester) async {
    final statement = await pump(tester);

    expect(find.text(statement.title), findsOneWidget);
    expect(find.text(statement.lines.first.what), findsOneWidget);
    expect(find.text(statement.closing.single), findsOneWidget);
    expect(find.textContaining('private note'), findsNothing);

    await tester.tap(find.text('Send as text'));
    await tester.pumpAndSettle();
    expect(share.texts, [statement.toText()]);
  });

  testWidgets('says so when sharing does not open', (tester) async {
    share.fails = true;
    await pump(tester);
    await tester.tap(find.text('Send as text'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a long history lists the newest 40 and counts the rest', (
    tester,
  ) async {
    final statement = await pump(tester, rows: 43);
    expect(find.text('3 earlier entries not listed'), findsOneWidget);
    expect(find.text(statement.lines[2].what), findsNothing);
    expect(find.text(statement.lines[3].what), findsOneWidget);
    expect(find.text(statement.lines.last.what), findsOneWidget);
  });

  testWidgets('Arabic on a phone narrower than the picture', (tester) async {
    await pump(tester, locale: 'ar', width: 320);
    expect(tester.takeException(), isNull);
  });
}
