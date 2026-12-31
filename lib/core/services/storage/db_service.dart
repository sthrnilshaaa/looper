import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../../features/library/domain/models/models.dart';
export '../../../features/library/domain/models/models.dart';
import '../../utils/logger_helper.dart';

class DbService {
  static Isar? _instance;
  static String? _directory;
  static Future<void>? _opening;
  static Future<void>? _reopening;
  static bool _invalidated = false;

  /// Tests open their own named database and hand it in here.
  @visibleForTesting
  static set isar(Isar value) {
    _instance = value;
    _invalidated = false;
  }

  static Isar get isar {
    final active = Isar.getInstance();
    if (!_invalidated && active != null && active.isOpen) {
      _instance = active;
      return active;
    }

    final cached = _instance;
    if (!_invalidated && cached != null && cached.isOpen) return cached;

    final directory = _directory;
    if (!_invalidated &&
        directory != null &&
        _opening == null &&
        _reopening == null) {
      try {
        final reopened = Isar.openSync(_schemas, directory: directory);
        _instance = reopened;
        LoggerHelper.write('DbService: Reopened a closed Isar instance.');
        return reopened;
      } catch (error, stack) {
        _invalidated = true;
        LoggerHelper.write(
          'DbService: Synchronous Isar reopen failed.',
          error,
          stack,
        );
      }
    }

    throw StateError(
      'The Isar database is unavailable. Await DbService.init() or '
      'DbService.reopen() before use.',
    );
  }

  static Future<void> init() async {
    final reopening = _reopening;
    if (reopening != null) {
      await reopening;
      return;
    }
    if (_invalidated) {
      await reopen();
      return;
    }

    final active = Isar.getInstance();
    if (!_invalidated && active != null && active.isOpen) {
      _instance = active;
      LoggerHelper.write(
        'DbService: Isar database already open, reusing active instance.',
      );
      return;
    }

    final opening = _opening;
    if (opening != null) {
      await opening;
      return;
    }

    final openFuture = _openDatabase();
    _opening = openFuture;
    try {
      await openFuture;
    } finally {
      if (identical(_opening, openFuture)) _opening = null;
    }
  }

  /// Runs a database operation once more after reopening Isar when MDBX reports
  /// an invalid database handle. Other Isar errors are passed to the caller.
  static Future<T> withRecovery<T>({
    required String operation,
    required Future<T> Function(Isar database) action,
  }) async {
    await init();
    final database = isar;
    try {
      return await action(database);
    } on IsarError catch (error, stack) {
      if (!_isBadDatabaseHandle(error)) rethrow;

      LoggerHelper.write(
        'DbService: Recovering Isar after $operation failed: $error',
        error,
        stack,
      );
      try {
        await reopen(invalidInstance: database);
        return await action(isar);
      } catch (retryError, retryStack) {
        LoggerHelper.write(
          'DbService: Isar recovery retry failed during $operation.',
          retryError,
          retryStack,
        );
        throw StateError(
          'Could not access the local database while $operation, even after '
          'reopening it. Retry the operation; if it continues, restart Looper.',
        );
      }
    }
  }

  /// Closes an invalid handle and opens the database with the current schema.
  static Future<void> reopen({Isar? invalidInstance}) async {
    final currentRecovery = _reopening;
    if (currentRecovery != null) {
      await currentRecovery;
      return;
    }

    _invalidated = true;
    final recovery = _reopenDatabase(invalidInstance);
    _reopening = recovery;
    try {
      await recovery;
    } finally {
      if (identical(_reopening, recovery)) _reopening = null;
    }
  }

  static Future<void> _reopenDatabase(Isar? invalidInstance) async {
    final opening = _opening;
    if (opening != null) {
      try {
        await opening;
      } catch (_) {
        // Continue by opening against the current on-disk database.
      }
    }

    final active = Isar.getInstance();
    if (active != null &&
        active.isOpen &&
        invalidInstance != null &&
        !identical(active, invalidInstance)) {
      try {
        if (invalidInstance.isOpen) await invalidInstance.close();
      } catch (error, stack) {
        LoggerHelper.write(
          'DbService: Could not close an older Isar handle.',
          error,
          stack,
        );
      }
      _instance = active;
      _invalidated = false;
      return;
    }

    final stale = invalidInstance ?? active ?? _instance;
    if (stale != null && stale.isOpen) {
      try {
        await stale.close();
      } catch (error, stack) {
        LoggerHelper.write(
          'DbService: Closing stale Isar failed.',
          error,
          stack,
        );
        final stillActive = Isar.getInstance();
        if (identical(stillActive, stale) && stillActive!.isOpen) {
          rethrow;
        }
      }
    }

    _instance = null;
    await _openDatabase();
  }

  static Future<void> _openDatabase() async {
    try {
      LoggerHelper.write('DbService: Getting application support directory...');
      final directory = _directory ??=
          (await getApplicationSupportDirectory()).path;
      LoggerHelper.write('DbService: Directory path: $directory');

      LoggerHelper.write('DbService: Opening Isar database schemas...');
      final opened = await Isar.open(_schemas, directory: directory);
      _instance = opened;
      _invalidated = false;
      LoggerHelper.write('DbService: Isar opened successfully.');
    } catch (error, stack) {
      _instance = null;
      _invalidated = true;
      LoggerHelper.write('DbService: Opening Isar failed!', error, stack);
      rethrow;
    }
  }

  static bool _isBadDatabaseHandle(IsarError error) {
    final message = error.message.toUpperCase();
    return message.contains('MDBX_BAD_DBI') ||
        RegExp(r'\b-30780\b').hasMatch(message);
  }

  static List<CollectionSchema<dynamic>> get _schemas => [
    SongSchema,
    AlbumSchema,
    ArtistSchema,
    PlaylistSchema,
    AppSettingsSchema,
    PlayEventSchema,
    TrustedDeviceSchema,
  ];
}
