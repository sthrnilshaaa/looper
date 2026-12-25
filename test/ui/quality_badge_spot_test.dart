import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/ui/android/player/expanded/quality_badge_spot.dart';

void main() {
  group('Quality badge position', () {
    test('reads normalized positions and discards invalid preferences', () {
      expect(parseBadgeSpot([0.3, 1]), const Offset(0.3, 1));
      expect(parseBadgeSpot([double.nan, 0]), isNull);
      expect(parseBadgeSpot([2, 0]), isNull);
      expect(parseBadgeSpot([0]), isNull);
    });

    test('keeps the badge clear of playback controls', () {
      expect(freeBadgeTop(72, 18, 0, 160, [(60, 90)]), 90);
      expect(freeBadgeTop(51, 18, 0, 160, [(60, 90)]), 42);
      expect(freeBadgeTop(-8, 18, 0, 160, const []), 0);
    });
  });
}
