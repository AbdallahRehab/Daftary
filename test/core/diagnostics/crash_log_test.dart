import 'dart:io';

import 'package:daftary/core/diagnostics/crash_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late CrashLog log;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('crash_log_test');
    log = CrashLog(
      directory: () async => directory,
      now: () => DateTime.utc(2026, 12, 28),
    );
  });
  tearDown(() => directory.delete(recursive: true));

  test('keeps the kind of error and the place, never the message', () async {
    await log.record(
      const FormatException('Mona owes 1,700'),
      StackTrace.fromString('#0 save (package:daftary/a.dart:1:2)'),
    );
    final report = await log.read();
    expect(report, contains('2026-12-28T00:00:00.000Z FormatException'));
    expect(report, contains('package:daftary/a.dart:1:2'));
    expect(report, isNot(contains('Mona')));
    expect(report, isNot(contains('1,700')));
  });

  test('errors at the same moment are all kept, up to the newest '
      '20', () async {
    await Future.wait([
      for (var i = 0; i < CrashLog.maxEntries + 5; i++)
        log.record(StateError('x'), StackTrace.fromString('#0 frame$i')),
    ]);
    final report = (await log.read())!;
    expect('StateError'.allMatches(report), hasLength(CrashLog.maxEntries));
    expect(report, isNot(contains('frame4\n')));
    expect(report, contains('frame24'));
  });

  test('empty until something happens, and after clearing', () async {
    expect(await log.read(), isNull);
    await log.record(StateError('x'), null);
    await log.clear();
    expect(await log.read(), isNull);
  });

  test('a folder that cannot be opened is not another error', () async {
    final broken = CrashLog(
      directory: () => throw const FileSystemException('no'),
    );
    await broken.record(StateError('x'), null);
    expect(await broken.read(), isNull);
  });
}
