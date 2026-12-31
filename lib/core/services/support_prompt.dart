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

/// Progress of the donation goal, from `goal` in `media/support.json`:
/// `{"title": "This month's goal", "raised": 3200, "target": 10000,
/// "currency": "₹", "updated": "2026-12-29"}`. Ko-fi has no way to read a goal
/// from an app, so the numbers are kept there by hand.
class SupportGoal {
  const SupportGoal({
    required this.title,
    required this.raised,
    required this.target,
    this.currency = '',
    this.updated,
  });

  final String title;
  final num raised;
  final num target;
  final String currency;

  /// When the numbers were last changed (UTC day).
  final DateTime? updated;

  double get progress => (raised / target).clamp(0, 1).toDouble();

  /// Null, so nothing is shown, when it is switched off or incomplete.
  static SupportGoal? fromJson(Object? json) {
    if (json is! Map<String, dynamic> || json['enabled'] == false) return null;
    final title = _nonEmptyString(json, 'title');
    final raised = json['raised'];
    final target = json['target'];
    if (title == null ||
        raised is! num ||
        target is! num ||
        !raised.isFinite ||
        !target.isFinite ||
        raised < 0 ||
        target <= 0) {
      return null;
    }
    final updated = DateTime.tryParse(_nonEmptyString(json, 'updated') ?? '');
    return SupportGoal(
      title: title,
      raised: raised,
      target: target,
      currency: _nonEmptyString(json, 'currency') ?? '',
      updated: updated == null ? null : _utcDay(updated),
    );
  }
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

  /// `media/support.json`, for the goal and the ways to pay. Without
  /// [allowInternet] it is the one fetched last; null when there is none.
  static Future<Map<String, dynamic>?> config({
    required bool allowInternet,
    String? flavor,
    http.Client? client,
  }) async => _loadDailyRemoteMap(
    storeKey: _storeKey,
    data: await _readStore(_storeKey),
    url: AppLinks.remoteSupportConfig,
    today: _utcDay(),
    allowInternet: allowInternet,
    flavor: flavor,
    client: client,
  );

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

    final effDefault = remote == null
        ? defaultDays
        : (_positiveInt(remote, 'defaultDays') ?? defaultDays);
    final effStar = remote == null
        ? starDays
        : (_positiveInt(remote, 'starDays') ?? starDays);
    final effKofi = remote == null
        ? kofiDays
        : (_positiveInt(remote, 'kofiDays') ?? kofiDays);
    final effNoThanks = remote == null
        ? effDefault
        : (_positiveInt(remote, 'noThanksDays') ?? effDefault);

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

/// Decides when "Enjoying Looper?" and Looper's age open by themselves, and
/// keeps all these sheets to one a day.
class SupportMoments {
  SupportMoments._();

  /// The first commit of Looper.
  static final DateTime birthday = DateTime.utc(2026, 5, 2);

  static const int enjoyAfterDays = 7;
  static const int _enjoyTimes = 3;
  static const int _ageWindowDays = 14;
  static const String _storeKey = 'support_moments_v1';

  /// Months whose sheet may show on [today]: 3, 6, 9, 12, then every 6. Null
  /// when the last one is more than [_ageWindowDays] ago.
  static int? milestone(DateTime today) {
    final day = _utcDay(today);
    var months = (day.year - birthday.year) * 12 + day.month - birthday.month;
    if (day.day < birthday.day) months--;
    if (months < 3) return null;
    final step = months < 12 ? 3 : 6;
    final reached = months - months % step;
    final since = day.difference(
      DateTime.utc(birthday.year, birthday.month + reached, birthday.day),
    );
    return since.inDays <= _ageWindowDays ? reached : null;
  }

  /// Any of the sheets opened: no other one opens by itself today.
  static Future<void> noteSheet({DateTime? now}) =>
      _write({'lastSheet': _utcDay(now).toIso8601String()});

  static Future<bool> hadSheetToday({DateTime? now}) async =>
      (await _readStore(_storeKey))['lastSheet'] ==
      _utcDay(now).toIso8601String();

  /// The months of the age sheet that is due, or null.
  static Future<int?> dueAge({DateTime? installed, DateTime? now}) async {
    final reached = milestone(now ?? DateTime.now());
    if (reached == null || _usedFor(installed, now) < 3) return null;
    final shown = (await _readStore(_storeKey))['ageShown'];
    return shown is int && shown >= reached ? null : reached;
  }

  static Future<void> markAge(int months) => _write({'ageShown': months});

  static Future<bool> isEnjoyDue({DateTime? installed, DateTime? now}) async {
    if (_usedFor(installed, now) < enjoyAfterDays) return false;
    final data = await _readStore(_storeKey);
    if (data['enjoyDone'] == true) return false;
    final next = DateTime.tryParse(data['enjoyNext'] as String? ?? '');
    return next == null || !_utcDay(now).isBefore(next);
  }

  /// Opened: asked again in a week unless [markEnjoyDone] follows, but only
  /// [_enjoyTimes] times in all.
  static Future<void> markEnjoyAsked({DateTime? now}) async {
    final asked = (await _readStore(_storeKey))['enjoyAsked'];
    final times = (asked is int ? asked : 0) + 1;
    await _write({
      'enjoyAsked': times,
      'enjoyNext': _utcDay(
        now,
      ).add(const Duration(days: enjoyAfterDays)).toIso8601String(),
      if (times >= _enjoyTimes) 'enjoyDone': true,
    });
  }

  static Future<void> markEnjoyDone() => _write({'enjoyDone': true});

  static int _usedFor(DateTime? installed, DateTime? now) => installed == null
      ? 0
      : _utcDay(now).difference(_utcDay(installed)).inDays;

  static Future<void> _write(Map<String, Object> values) async =>
      LocalJsonStore.write(_storeKey, {
        ...await _readStore(_storeKey),
        ...values,
      });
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
