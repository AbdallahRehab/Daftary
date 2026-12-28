import 'package:daftary/core/database/app_database.dart'
    hide NotificationPreference;
import 'package:daftary/core/date/app_clock.dart';
import 'package:daftary/core/error/failure.dart';
import 'package:daftary/core/money/money.dart';
import 'package:daftary/features/insights_notifications/data/services/localized_notification_composer.dart';
import 'package:daftary/features/insights_notifications/data/services/repayment_reminders.dart';
import 'package:daftary/features/insights_notifications/domain/entities/notification_preference.dart';
import 'package:daftary/features/insights_notifications/domain/ports/notification_language_provider.dart';
import 'package:daftary/features/insights_notifications/domain/repositories/notification_preference_repository.dart';
import 'package:daftary/features/insights_notifications/domain/services/notification_scheduler.dart';
import 'package:daftary/features/transactions/domain/entities/money_transaction.dart';
import 'package:daftary/features/transactions/domain/entities/upcoming_repayment.dart';
import 'package:daftary/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _Db extends Fake implements AppDatabase {}

class _Transactions extends Mock implements TransactionsRepository {}

class _Preferences extends Mock implements NotificationPreferenceRepository {}

class _Scheduler extends Mock implements NotificationScheduler {}

class _Language implements NotificationLanguageProvider {
  @override
  Future<String> currentLanguageCode() async => 'en';
}

class _Clock implements AppClock {
  @override
  DateTime now() => DateTime(2026, 11, 5, 9);
}

void main() {
  late _Transactions transactions;
  late _Preferences preferences;
  late _Scheduler scheduler;
  late RepaymentReminders reminders;

  UpcomingRepayment repayment(int day, {String id = 't'}) => UpcomingRepayment(
    transactionId: '$id$day',
    personId: 'p1',
    personName: 'Ahmed',
    direction: TransactionDirection.given,
    remaining: const Money.egp(50000),
    dueDate: DateTime(2026, 11, day),
  );

  void prefer(NotificationPreference preference) => when(
    () => preferences.getPreference(),
  ).thenAnswer((_) async => Right(preference));

  void due(List<UpcomingRepayment> items) => when(
    () => transactions.getUpcomingRepayments(),
  ).thenAnswer((_) async => Right(items));

  /// What the last pass handed to the scheduler.
  List<ScheduledNotification> scheduled() =>
      verify(
            () => scheduler.replaceRepaymentReminders(captureAny()),
          ).captured.last
          as List<ScheduledNotification>;

  final on = NotificationPreference.defaults.copyWith(isEnabled: true);

  setUpAll(() => registerFallbackValue(<ScheduledNotification>[]));

  setUp(() {
    transactions = _Transactions();
    preferences = _Preferences();
    scheduler = _Scheduler();
    when(
      () => scheduler.replaceRepaymentReminders(any()),
    ).thenAnswer((_) async => const Right(unit));
    reminders = RepaymentReminders(
      _Db(),
      transactions,
      preferences,
      _Language(),
      const LocalizedNotificationComposer(),
      scheduler,
      _Clock(),
    );
  });

  test('schedules the due day at 10:00, skipping days already past', () async {
    prefer(on);
    due([repayment(4), repayment(5), repayment(9)]);
    await reminders.sync();

    final result = scheduled();
    expect(result.map((r) => r.deliverAt), [
      DateTime(2026, 11, 5, 10),
      DateTime(2026, 11, 9, 10),
    ]);
    final first = result.first.notification;
    expect(first.title, contains('Ahmed'));
    // Shown on a locked phone: no amount.
    expect('${first.title} ${first.body}', isNot(contains('500')));
    expect(first.deepLinkTarget.encode(), 'repaymentDue:p1/t5');
  });

  test('waits for the end of quiet hours', () async {
    prefer(on.copyWith(quietHoursStart: 22 * 60, quietHoursEnd: 11 * 60));
    due([repayment(9)]);
    await reminders.sync();
    expect(scheduled().single.deliverAt, DateTime(2026, 11, 9, 11));
  });

  test('switched off: clears what was scheduled', () async {
    prefer(NotificationPreference.defaults);
    await reminders.sync();
    expect(scheduled(), isEmpty);
    verifyNever(() => transactions.getUpcomingRepayments());
  });

  test('a failed read leaves the schedule alone', () async {
    prefer(on);
    when(
      () => transactions.getUpcomingRepayments(),
    ).thenAnswer((_) async => const Left(CacheFailure('x')));
    await reminders.sync();
    verifyNever(() => scheduler.replaceRepaymentReminders(any()));
  });
}
