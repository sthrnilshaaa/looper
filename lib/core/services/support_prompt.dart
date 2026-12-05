import 'dart:convert';

import 'package:flutter/services.dart' show appFlavor;
import 'package:http/http.dart' as http;
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/services/update/github_release.dart';
import 'package:looper_player/core/utils/app_links.dart';
import 'package:package_info_plus/package_info_plus.dart';

// UTC calendar day, so a DST shift can't make a N-day gap read as N-1.
DateTime _utcDay([DateTime? now]) {
  final n = now ?? DateTime.now();
  return DateTime.utc(n.year, n.month, n.day);
}

Future<Map<String, dynamic>> _readStore(String key) async {
  final raw = await LocalJsonStore.read(key);
  return raw is Map<String, dynamic> ? raw : <String, dynamic>{};
}

/// Fetches [url] at most once per UTC day on non-Play builds when
/// [allowInternet] is true, caching the decoded JSON map under `remoteConfig`
/// in [storeKey].
Future<Map<String, dynamic>?> _loadDailyRemoteMap({
  required String storeKey,
  required Map<String, dynamic> data,
  required String url,
  required DateTime today,
  required bool allowInternet,
  String? flavor,
  http.Client? client,
}) async {
  if ((flavor ?? appFlavor) == 'play') return null;

  final todayIso = today.toIso8601String();
  if (allowInternet && data['lastFetchDay'] != todayIso) {
    final ownsClient = client == null;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          data['remoteConfig'] = decoded;
        }
        data['lastFetchDay'] = todayIso;
        await LocalJsonStore.write(storeKey, data);
      } else if (response.statusCode == 404) {
        data.remove('remoteConfig');
        data['lastFetchDay'] = todayIso;
        await LocalJsonStore.write(storeKey, data);
      }
    } catch (_) {
      // Offline or parse failure: keep any cached config and try again later.
    } finally {
      if (ownsClient) httpClient.close();
    }
  }

  final cached = data['remoteConfig'];
  return cached is Map<String, dynamic> ? cached : null;
}

int? _positiveInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  return value is int && value >= 1 ? value : null;
}

String? _nonEmptyString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Remote schedule & enablement for the Support Us (Ko-fi) sheet.
class SupportSchedule {
  final bool shouldShow;
  final int defaultDays;
  final int starDays;
  final int kofiDays;
  final int noThanksDays;

  const SupportSchedule({
    required this.shouldShow,
    this.defaultDays = SupportPrompt.defaultDays,
    this.starDays = SupportPrompt.starDays,
    this.kofiDays = SupportPrompt.kofiDays,
    this.noThanksDays = SupportPrompt.defaultDays,
  });

  static const skip = SupportSchedule(shouldShow: false);
}

/// Decides when the "Support Looper" sheet opens by itself.
///
/// First open after install, then every [defaultDays] days. Tapping
/// "Star on GitHub" sets the wait to [starDays], Ko-fi to [kofiDays], and
/// "No, thanks" (or swiping away) keeps `noThanksDays` (defaulting to
/// [defaultDays]). Non-Play builds can override these intervals and `enabled`
/// via `media/support.json` (fetched at most once a day when internet is
/// allowed). Kept in LocalJsonStore rather than AppSettings so it never ends
/// up in settings backups.
class SupportPrompt {
  SupportPrompt._();

  static const int defaultDays = 3;
  static const int starDays = 5;
  static const int kofiDays = 7;
  static const String _storeKey = 'support_sheet';

  /// Evaluates whether the Support Us sheet should open automatically now.
  static Future<SupportSchedule> checkDue({
    required bool allowInternet,
    String? flavor,
    DateTime? now,
    http.Client? client,
  }) async {
    final data = await _readStore(_storeKey);
    if (data['dismissed'] == true) return SupportSchedule.skip;

    final today = _utcDay(now);
    final remote = await _loadDailyRemoteMap(
      storeKey: _storeKey,
      data: data,
      url: AppLinks.remoteSupportConfig,
      today: today,
      allowInternet: allowInternet,
      flavor: flavor,
      client: client,
    );

    if (remote != null && remote['enabled'] == false) {
      return SupportSchedule.skip;
    }

    final effDefault =
        remote == null ? defaultDays : (_positiveInt(remote, 'defaultDays') ?? defaultDays);
    final effStar =
        remote == null ? starDays : (_positiveInt(remote, 'starDays') ?? starDays);
    final effKofi =
        remote == null ? kofiDays : (_positiveInt(remote, 'kofiDays') ?? kofiDays);
    final effNoThanks =
        remote == null ? effDefault : (_positiveInt(remote, 'noThanksDays') ?? effDefault);

    final last = DateTime.tryParse(data['lastShown'] as String? ?? '');
    final wait = data['intervalDays'] as int? ?? effDefault;
    final due = last == null || today.difference(last).inDays >= wait;
    if (!due) return SupportSchedule.skip;

    return SupportSchedule(
      shouldShow: true,
      defaultDays: effDefault,
      starDays: effStar,
      kofiDays: effKofi,
      noThanksDays: effNoThanks,
    );
  }

  /// Whether the sheet should open by itself now (local schedule only).
  static Future<bool> isDue() async =>
      (await checkDue(allowInternet: false)).shouldShow;

  /// Call whenever the sheet opens: restarts the wait at [waitDays].
  static Future<void> markShown({int waitDays = defaultDays}) async {
    final data = await _readStore(_storeKey);
    data['lastShown'] = _utcDay().toIso8601String();
    data['intervalDays'] = waitDays < 1 ? 1 : waitDays;
    await LocalJsonStore.write(_storeKey, data);
  }

  /// Sets this showing's wait to [days] (e.g. after tapping Star or Ko-fi).
  static Future<void> extendTo(int days) async {
    final data = await _readStore(_storeKey);
    data['intervalDays'] = days < 1 ? 1 : days;
    await LocalJsonStore.write(_storeKey, data);
  }

  /// Suppresses future automatic support prompts (Settings can still open it).
  static Future<void> dismissForever() async {
    final data = await _readStore(_storeKey);
    data['dismissed'] = true;
    await LocalJsonStore.write(_storeKey, data);
  }
}

/// Remote alert / announcement from `media/messages.json`, shown in the same
/// sheet style as Support Us.
class RemoteMessage {
  final String id;
  final String title;
  final String body;
  final String? backdrop;
  final String? button;
  final String? url;
  final String? minVersion;
  final DateTime? start;
  final DateTime? end;

  const RemoteMessage({
    required this.id,
    required this.title,
    required this.body,
    this.backdrop,
    this.button,
    this.url,
    this.minVersion,
    this.start,
    this.end,
  });

  static RemoteMessage? fromJson(Map<String, dynamic> json) {
    if (json['enabled'] == false) return null;
    final id = _nonEmptyString(json, 'id');
    final title = _nonEmptyString(json, 'title');
    final body = _nonEmptyString(json, 'body');
    if (id == null || title == null || body == null) return null;

    DateTime? utcDate(String key) {
      final raw = _nonEmptyString(json, key);
      if (raw == null) return null;
      final parsed = DateTime.tryParse(raw);
      return parsed == null
          ? null
          : DateTime.utc(parsed.year, parsed.month, parsed.day);
    }

    final rawUrl = _nonEmptyString(json, 'url');
    final parsedUrl = rawUrl == null ? null : Uri.tryParse(rawUrl);
    final safeUrl =
        parsedUrl != null &&
            (parsedUrl.scheme == 'https' || parsedUrl.scheme == 'http')
        ? rawUrl
        : null;

    return RemoteMessage(
      id: id,
      title: title,
      body: body,
      backdrop: _nonEmptyString(json, 'backdrop'),
      button: _nonEmptyString(json, 'button'),
      url: safeUrl,
      minVersion: _nonEmptyString(json, 'minVersion'),
      start: utcDate('start'),
      end: utcDate('end'),
    );
  }
}

/// Checks `media/messages.json` once a day (non-Play builds, internet allowed)
/// and returns an unseen active [RemoteMessage] when one should be displayed.
class RemoteMessagePrompt {
  RemoteMessagePrompt._();

  static const String _storeKey = 'remote_messages_v1';

  static Future<RemoteMessage?> checkDue({
    required bool allowInternet,
    String? flavor,
    String? appVersion,
    DateTime? now,
    http.Client? client,
  }) async {
    final data = await _readStore(_storeKey);
    final today = _utcDay(now);
    final raw = await _loadDailyRemoteMap(
      storeKey: _storeKey,
      data: data,
      url: AppLinks.remoteMessages,
      today: today,
      allowInternet: allowInternet,
      flavor: flavor,
      client: client,
    );
    if (raw == null) return null;

    final message = RemoteMessage.fromJson(raw);
    if (message == null) return null;

    final seen = data['seenIds'];
    if (seen is List && seen.contains(message.id)) return null;

    if (message.start != null && today.isBefore(message.start!)) return null;
    if (message.end != null && today.isAfter(message.end!)) return null;

    if (message.minVersion != null) {
      final current = appVersion ?? (await PackageInfo.fromPlatform()).version;
      if (isNewerVersion(current, message.minVersion!)) return null;
    }

    return message;
  }

  /// Marks [id] as shown so the same alert only appears once per user.
  static Future<void> markSeen(String id) async {
    final data = await _readStore(_storeKey);
    final seen = (data['seenIds'] as List?)?.cast<String>().toList() ?? [];
    if (!seen.contains(id)) {
      seen.add(id);
      data['seenIds'] = seen;
      await LocalJsonStore.write(_storeKey, data);
    }
  }
}
