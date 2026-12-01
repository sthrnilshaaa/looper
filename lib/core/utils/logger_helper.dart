import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../services/appambit_reporter.dart';

/// The app log: one file per launch under `logs/`, the last [_keepSessions]
/// kept. Exporting joins them into one file, so a shared log covers what
/// happened over the last few sessions (with ActivityLog's taps and screens).
class LoggerHelper {
  static File? _logFile;
  static bool _initialized = false;
  static Directory? _dir;

  static const _keepSessions = 4;

  /// Past this many bytes a session only logs errors (a runaway logger
  /// must not fill the phone).
  static const _sessionCap = 8 * 1024 * 1024;
  static int _bytes = 0;
  static bool _capped = false;

  /// debugPrint as it was before init routed it into the file too.
  static DebugPrintCallback _print = debugPrint;

  // Every file operation (append, rotate, clear) is chained onto this so only
  // one is in flight at a time. Dart's FileMode.append is not O_APPEND: each
  // writeAsString opens the file and seeks to the end as it was at that
  // moment, so overlapping un-awaited writes (mpv's log callback alone can
  // fire several per millisecond) land on the same offset and overwrite each
  // other, leaving torn lines like "arting..." in the log.
  static Future<void> _fileQueue = Future.value();

  static Future<void> _enqueue(Future<void> Function() task) {
    final result = _fileQueue.then((_) => task());
    // The chain itself never carries an error: one failed operation must not
    // wedge every later write. The caller still sees it via `result`.
    _fileQueue = result.catchError((_) {});
    return result;
  }

  static Future<void> init() async {
    if (_initialized) return;
    try {
      final support = await getApplicationSupportDirectory();
      final dir = _dir = Directory('${support.path}/logs');
      await dir.create(recursive: true);
      // The single-file logs of older versions.
      for (final old in ['app_logs.txt', 'app_logs_old.txt']) {
        final f = File('${support.path}/$old');
        if (await f.exists()) await f.delete();
      }
      final sessions = await _sessions();
      for (final f in sessions.take(
        (sessions.length - (_keepSessions - 1)).clamp(0, sessions.length),
      )) {
        await f.delete();
      }
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      _logFile = File('${dir.path}/session_$stamp.txt');
      _initialized = true;

      // Everything printed through debugPrint (the app's and packages'
      // own logging) lands in the file too.
      _print = debugPrint;
      // Release builds keep it out of the system log (logcat): the app's
      // log file is the one place logs go.
      debugPrint = (String? message, {int? wrapWidth}) {
        if (kDebugMode) _print(message, wrapWidth: wrapWidth);
        if (message != null) _append('[${_now()}] $message\n');
      };

      await _append(await _header());
    } catch (e) {
      debugPrint('Failed to initialize LoggerHelper: $e');
    }
  }

  /// Session files, oldest first (their names sort by time).
  static Future<List<File>> _sessions() async {
    final dir = _dir;
    if (dir == null || !await dir.exists()) return [];
    final files = await dir
        .list()
        .where((e) => e is File && e.path.contains('session_'))
        .cast<File>()
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  static String _now() => DateTime.now().toIso8601String();

  static Future<String> _header() async {
    String version = '?';
    try {
      final info = await PackageInfo.fromPlatform();
      version = '${info.version} (${info.buildNumber}) ${info.packageName}';
    } catch (_) {}
    final view = PlatformDispatcher.instance.implicitView;
    final size = view == null
        ? '?'
        : '${(view.physicalSize.width / view.devicePixelRatio).round()}x'
              '${(view.physicalSize.height / view.devicePixelRatio).round()} dp'
              ' @${view.devicePixelRatio}x';
    return '===== Session started ${_now()} =====\n'
        'App: $version\n'
        'OS: ${Platform.operatingSystem} ${Platform.operatingSystemVersion}\n'
        'Screen: $size\n'
        'Locale: ${PlatformDispatcher.instance.locale}\n'
        '=====================================\n';
  }

  /// Appends [text] to the session file, in order with every other write.
  static Future<void> _append(String text, {bool important = false}) {
    if (!_initialized || _logFile == null) return Future.value();
    if (_capped && !important) return Future.value();
    _bytes += text.length;
    if (_bytes > _sessionCap && !_capped) {
      _capped = true;
      text += '[${_now()}] --- log cap reached: only errors from here ---\n';
    }
    return _enqueue(() async {
      try {
        await _logFile!.writeAsString(text, mode: FileMode.append, flush: true);
      } catch (e) {
        _print('LoggerHelper: Failed to write log: $e');
      }
    });
  }

  static Future<void> write(
    String message, [
    dynamic error,
    StackTrace? stack,
  ]) async {
    await _write(message, error, stack, reportRemotely: true);
  }

  /// Writes an error locally when another crash handler already reports it.
  static Future<void> writeLocal(
    String message, [
    dynamic error,
    StackTrace? stack,
  ]) async {
    await _write(message, error, stack, reportRemotely: false);
  }

  static Future<void> _write(
    String message,
    dynamic error,
    StackTrace? stack, {
    required bool reportRemotely,
  }) async {
    final timestamp = DateTime.now().toIso8601String();
    final logLine =
        '[$timestamp] $message${error != null ? '\nError: $error' : ''}${stack != null ? '\nStacktrace:\n$stack' : ''}\n';

    // The saved print, not debugPrint: that one now writes to the file too.
    // Only while developing: release logs stay out of logcat.
    if (kDebugMode) _print(logLine.trim());

    // Queued before the remote report is awaited (not after, as it used to
    // be) so a slow report can't reorder lines relative to other callers, and
    // one that throws can't skip the local write.
    final localWrite = _append(logLine, important: error != null);

    if (reportRemotely && (error != null || stack != null)) {
      await AppAmbitReporter.reportError(
        message: message,
        exception: error,
        stackTrace: stack,
      );
    }

    await localWrite;
  }

  static Future<File?> getLogFile() async {
    if (!_initialized) await init();
    // Let queued appends land first so an export/share reads a complete file.
    await _fileQueue;
    return _logFile;
  }

  /// Shares one file with the last sessions' logs, oldest first.
  static Future<void> exportLogs() async {
    try {
      if (!_initialized) await init();
      await _fileQueue;
      final buffer = StringBuffer();
      for (final f in await _sessions()) {
        buffer
          ..writeln('##### ${f.uri.pathSegments.last} #####')
          ..write(await f.readAsString())
          ..writeln();
      }
      final tmp = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final out = File('${tmp.path}/looper_logs_$stamp.txt');
      await out.writeAsString(buffer.toString(), flush: true);
      await Share.shareXFiles([
        XFile(out.path),
      ], text: 'Looper Player Diagnostic Logs');
    } catch (e) {
      write('Failed to export logs', e);
    }
  }

  /// Deletes the earlier sessions and empties this one.
  static Future<void> clearLogs() async {
    try {
      final current = await getLogFile();
      for (final f in await _sessions()) {
        if (f.path != current?.path) await f.delete();
      }
      if (current != null && await current.exists()) {
        await _enqueue(
          () => current.writeAsString('', mode: FileMode.write, flush: true),
        );
        _bytes = 0;
        _capped = false;
        await write('--- Logs Cleared ---');
      }
    } catch (e) {
      write('Failed to clear logs', e);
    }
  }

  /// A line for the log file only: never printed, never reported (the
  /// user's taps and screens, ActivityLog).
  static void record(String message) => _append('[${_now()}] $message\n');

  static Future<String> saveCrashLog(String error, StackTrace? stack) async {
    final timestamp = DateTime.now().toIso8601String();
    final crashContent =
        '=== LOOPER PLAYER CRASH REPORT ===\n'
        'Timestamp: $timestamp\n'
        'OS: ${Platform.operatingSystem} (${Platform.operatingSystemVersion})\n'
        'Error: $error\n'
        'Stacktrace:\n$stack\n'
        '==================================\n';

    // Target 1: Public Download folder on Android/Linux
    try {
      String? downloadDirPath;
      if (Platform.isAndroid) {
        downloadDirPath = '/storage/emulated/0/Download';
      } else {
        final dir = await getDownloadsDirectory();
        downloadDirPath = dir?.path;
      }

      if (downloadDirPath != null) {
        final downloadDir = Directory(downloadDirPath);
        if (await downloadDir.exists()) {
          final file = File('$downloadDirPath/looper_player_crash-logs.txt');
          await file.writeAsString(
            crashContent,
            mode: FileMode.write,
            flush: true,
          );
          return file.path;
        }
      }
    } catch (e) {
      debugPrint('Failed to save crash log to Downloads: $e');
    }

    // Target 2: External Storage (Android specific app folder)
    try {
      if (Platform.isAndroid) {
        final dir = await getExternalStorageDirectory();
        if (dir != null) {
          final file = File('${dir.path}/looper_player_crash-logs.txt');
          await file.writeAsString(
            crashContent,
            mode: FileMode.write,
            flush: true,
          );
          return file.path;
        }
      }
    } catch (e) {
      debugPrint('Failed to save crash log to External Storage: $e');
    }

    // Target 3: App Support Directory (Private, always works)
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/looper_player_crash-logs.txt');
      await file.writeAsString(crashContent, mode: FileMode.write, flush: true);
      return file.path;
    } catch (e) {
      debugPrint('Failed to save crash log to App Support: $e');
      return '';
    }
  }

  static Future<void> shareCrashLog(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await Share.shareXFiles([
          XFile(file.path),
        ], text: 'Looper Player Crash Log');
      }
    } catch (e) {
      write('Failed to share crash log', e);
    }
  }
}
