import 'dart:convert';
import 'dart:typed_data';

/// Who made a Looper Music code.
typedef LooperMusicCodeOwner = ({
  String deviceId,
  String name,
  String platform,
  String publicKeyBase64,
});

/// Reads whose device a Looper Music QR belongs to, or null.
///
/// Looper Music puts an internet invite and its Wi-Fi address in one QR. This
/// app only pairs over Wi-Fi, so it reads just the start of the invite, which
/// says who made it. The layout is Looper Music's `ConnectDirectInvite`:
/// version, session id, token, device id, name, platform, public key, and then
/// the internet parts.
LooperMusicCodeOwner? readLooperMusicCode(String text) {
  final match = RegExp(
    r'^looper://connect/(?:join\?d=|j\?)([A-Za-z0-9_-]{16,12000})(?:&|$)',
  ).firstMatch(text);
  if (match == null) return null;
  try {
    final bytes = base64Url.decode(base64Url.normalize(match[1]!));
    final version = bytes[0];
    if (version != 3 && version != 4) return null;
    var at = 1;

    int varint() {
      var value = 0;
      for (var shift = 0; shift <= 21; shift += 7) {
        final next = bytes[at++];
        value |= (next & 0x7f) << shift;
        if (next < 0x80) return value;
      }
      throw const FormatException('Length');
    }

    String field() {
      final head = varint();
      if (version == 4 && head == 1) return 'android';
      final part = Uint8List.sublistView(bytes, at, at += head >> 2);
      return _textOf(part, head & 3);
    }

    field(); // Session id.
    field(); // Token.
    final deviceId = field();
    final name = field();
    final platform = field();
    final key = field();
    if (base64Decode(key).length != 32) return null;
    return (
      deviceId: deviceId,
      name: name,
      platform: platform,
      publicKeyBase64: key,
    );
  } on FormatException {
    return null;
  } on RangeError {
    return null; // Cut short.
  }
}

/// Base64 and UUID text is packed as the bytes it stands for.
String _textOf(Uint8List bytes, int kind) {
  switch (kind) {
    case 1:
      return base64Url.encode(bytes).replaceAll('=', '');
    case 2:
      return base64Encode(bytes);
    case 3:
      final hex = [
        for (final b in bytes) b.toRadixString(16).padLeft(2, '0'),
      ].join();
      return [
        hex.substring(0, 8),
        hex.substring(8, 12),
        hex.substring(12, 16),
        hex.substring(16, 20),
        hex.substring(20),
      ].join('-');
    default:
      return utf8.decode(bytes);
  }
}
