import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/database/app_database.dart'
    hide NotificationPreference;
import '../../../../core/database/watch_tables.dart';
import '../../../../core/date/app_clock.dart';
import '../../../transactions/domain/repositories/transactions_repository.dart';
import '../../domain/entities/notification_preference.dart';
import '../../domain/ports/notification_language_provider.dart';
import '../../domain/repositories/notification_preference_repository.dart';
import '../../domain/services/notification_composer.dart';
import '../../domain/services/notification_scheduler.dart';
import '../../domain/services/quiet_hours.dart';

/// Keeps the phone's scheduled notifications in step with the loans that are
/// due to be paid back (024). Unlike the budget and savings notifications,
/// these are handed to the OS ahead of time, so they arrive on the day even
/// if the app is not opened.
///
/// Follows the same master switch and quiet hours as every other
/// notification, and never asks for permission.
@lazySingleton
class RepaymentReminders {
  RepaymentReminders(
    this._db,
    this._transactions,
    this._preferences,
    this._language,
    this._composer,
    this._scheduler,
    this._clock,
  );

  final AppDatabase _db;
  final TransactionsRepository _transactions;
  final NotificationPreferenceRepository _preferences;
  final NotificationLanguageProvider _language;
  final NotificationComposer _composer;
  final NotificationScheduler _scheduler;
  final AppClock _clock;

  /// The hour of the due day the reminder appears at.
  static const int reminderHour = 10;

  /// iOS keeps at most 64 pending notifications per app; the soonest ones
  /// are scheduled, and the rest follow as these pass.
  static const int maxReminders = 40;

  StreamSubscription<void>? _subscription;

  /// Reschedules now and after every change to a loan, a person or the
  /// notification and language settings. Idempotent.
  void start() {
    _subscription ??= _db
        .changesOf({
          _db.moneyTransactions,
          _db.people,
          _db.notificationPreferences,
          _db.appSettings,
        })
        .asyncMap((_) => sync())
        .listen((_) {}, onError: (Object _) {});
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// One full pass. A failed read keeps what is already scheduled.
  Future<void> sync() async {
    final preference = (await _preferences.getPreference()).toNullable();
    if (preference == null) return;
    if (!preference.isEnabled) {
      await _scheduler.replaceRepaymentReminders(const []);
      return;
    }
    final repayments = (await _transactions.getUpcomingRepayments())
        .toNullable();
    if (repayments == null) return;

    final now = _clock.now();
    final languageCode = await _language.currentLanguageCode();
    final reminders = <ScheduledNotification>[];
    for (final repayment in repayments) {
      if (reminders.length == maxReminders) break;
      final at = _reminderTime(repayment.dueDate, preference);
      if (!at.isAfter(now)) continue;
      reminders.add((
        notification: _composer.composeRepaymentDue(
          personId: repayment.personId,
          transactionId: repayment.transactionId,
          personName: repayment.personName,
          theyPayYou: repayment.theyPayYou,
          languageCode: languageCode,
        ),
        deliverAt: at,
      ));
    }
    await _scheduler.replaceRepaymentReminders(reminders);
  }

  static DateTime _reminderTime(DateTime day, NotificationPreference p) {
    final at = DateTime(day.year, day.month, day.day, reminderHour);
    return quietHoursDeliveryTime(p, at) ?? at;
  }
}
