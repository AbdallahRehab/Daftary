import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Unexpected errors, kept on the phone until the user chooses to send them
/// (024). Nothing leaves the phone by itself.
///
/// An entry holds the time, the kind of error and where in the code it
/// happened. It never holds the error's message: messages quote values, and
/// here a value can be a name or an amount.
@lazySingleton
class CrashLog {
  CrashLog({
    @ignoreParam Future<Directory> Function()? directory,
    @ignoreParam DateTime Function()? now,
  }) : _directory = directory ?? getApplicationSupportDirectory,
       _now = now ?? DateTime.now;

  static const int maxEntries = 20;
  static const int _maxFrames = 25;
  static const String _separator = '\n---\n';

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;

  /// Writes happen one at a time, so two errors at once cannot lose one.
  Future<void> _queue = Future.value();

  /// Adds the handlers for errors nothing else caught. Both keep the
  /// framework's own reporting.
  void install() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      unawaited(record(details.exception, details.stack));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(record(error, stack));
      return false;
    };
  }

  Future<void> record(Object error, StackTrace? stack) =>
      _queue = _queue.then((_) async {
        try {
          final file = await _file();
          final entries = [...await _entries(file), _describe(error, stack)];
          final kept = entries.length > maxEntries
              ? entries.sublist(entries.length - maxEntries)
              : entries;
          await file.writeAsString(kept.join(_separator), flush: true);
        } catch (_) {
          // Logging an error must never cause another one.
        }
      });

  /// The report to send, or `null` when there is nothing in it.
  Future<String?> read() async {
    await _queue;
    try {
      final entries = await _entries(await _file());
      if (entries.isEmpty) return null;
      return [
        'Daftary, ${Platform.operatingSystem} '
            '${Platform.operatingSystemVersion}',
        ...entries,
      ].join(_separator);
    } on FileSystemException {
      return null;
    }
  }

  Future<void> clear() => _queue = _queue.then((_) async {
    try {
      final file = await _file();
      if (file.existsSync()) await file.delete();
    } catch (_) {
      // Left for the next time.
    }
  });

  Future<File> _file() async =>
      File(p.join((await _directory()).path, 'crash_log.txt'));

  Future<List<String>> _entries(File file) async {
    if (!file.existsSync()) return [];
    final text = await file.readAsString();
    return text.isEmpty ? [] : text.split(_separator);
  }

  String _describe(Object error, StackTrace? stack) => [
    '${_now().toUtc().toIso8601String()} ${error.runtimeType}',
    ...'${stack ?? ''}'
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(_maxFrames),
  ].join('\n');
}
