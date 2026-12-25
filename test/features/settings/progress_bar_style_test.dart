import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';

void main() {
  group('ProgressBarStyle', () {
    test('preserves saved playhead indices when native is added', () {
      final settings = AppSettings();
      for (final (index, thumb) in [
        (0, ProgressThumbStyle.pill),
        (1, ProgressThumbStyle.round),
        (2, ProgressThumbStyle.none),
        (3, ProgressThumbStyle.native),
      ]) {
        settings.progressThumbStyle = index;
        expect(ProgressBarStyle.fromSettings(settings).thumbStyle, thumb);
      }
    });

    test('round trips separate effect switches and song-drawn design', () {
      final style = ProgressBarStyle.defaults.copyWith(
        design: ProgressBarDesign.meadow,
        thumbStyle: ProgressThumbStyle.native,
        effectsOn: false,
        beatFx: true,
        dragFx: false,
        ambientFx: false,
      );

      expect(
        ProgressBarStyle.fromSettings(style.applyTo(AppSettings())),
        style,
      );
    });
  });
}
