import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:looper_player/core/utils/app_links.dart';

enum SupportWay { upi, paypal, kofi }

/// The ways to pay that make sense where this phone is.
///
/// The UPI ID and PayPal link are built in from env.json, never taken from the
/// config on GitHub: whoever got into that could send the money to themselves.
/// `payments` in `media/support.json` only switches each one on or off:
/// `{"upi": true, "paypal": true, "kofi": true}`.
abstract final class SupportPayments {
  static const _upiId = String.fromEnvironment('SUPPORT_UPI_ID');
  static const _paypal = String.fromEnvironment('SUPPORT_PAYPAL');

  static final String upiId = cleanUpiId(_upiId);
  static final String paypalUrl = cleanPaypal(_paypal);

  /// `name@bank`, or empty when it isn't one.
  static String cleanUpiId(String raw) {
    final id = raw.trim();
    return RegExp(r'^[\w.\-]{2,}@[A-Za-z][A-Za-z0-9.]+$').hasMatch(id)
        ? id
        : '';
  }

  /// A PayPal link, also from `paypal.me/name`; empty when it isn't one.
  static String cleanPaypal(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return '';
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    const hosts = {
      'paypal.me',
      'www.paypal.me',
      'paypal.com',
      'www.paypal.com',
    };
    return uri != null &&
            uri.scheme == 'https' &&
            hosts.contains(uri.host) &&
            uri.path.length > 1
        ? uri.toString()
        : '';
  }

  /// Opens the UPI apps; also what the QR code says.
  static String get upiLink => 'upi://pay?pa=$upiId&pn=Looper&cu=INR';

  /// Where PayPal can't be used to pay an account in India: India itself (no
  /// domestic payments), and countries it doesn't serve.
  static const _noPaypal = {
    'IN', 'PK', 'BD', 'AF', 'IR', 'IQ', 'SY', 'LB', 'TR', //
    'RU', 'CU', 'KP', 'SD', 'MM',
  };

  static const _channel = MethodChannel('com.looper.player/audio_info');
  static String? _country;

  /// The SIM's or network's country, else the phone's region setting.
  static Future<String?> country() async {
    if (_country != null) return _country;
    try {
      _country = await _channel.invokeMethod<String>('deviceCountry');
    } catch (_) {
      // Not Android, or no phone part: the region setting has to do.
    }
    return _country ??= PlatformDispatcher.instance.locale.countryCode;
  }

  /// What to offer in [country], best first. [switches] is `payments` of the
  /// config; whatever it doesn't turn off is on. The Play build never reads
  /// the config, so it keeps to Ko-fi.
  static List<SupportWay> ways({
    required String? country,
    Object? switches,
    String? upi,
    String? paypal,
    String? flavor,
  }) {
    final code = country?.toUpperCase();
    final play = (flavor ?? appFlavor) == 'play';
    bool on(String key) => switches is! Map || switches[key] != false;
    return [
      if (!play && code == 'IN' && (upi ?? upiId).isNotEmpty && on('upi'))
        SupportWay.upi,
      if (!play &&
          !_noPaypal.contains(code) &&
          (paypal ?? paypalUrl).isNotEmpty &&
          on('paypal'))
        SupportWay.paypal,
      if (AppLinks.koFi.isNotEmpty && on('kofi')) SupportWay.kofi,
    ];
  }
}
