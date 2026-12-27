import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:looper_player/ui/widgets/player/seek_buffering.dart';

/// A squiggly Variant of the default [Slider] track.
/// Similar to that in the Android 13 Media Control.
/// Track for the [SquigglySlider] introduced with this package.
///
/// It paints a moving sinus-curve with rounded edges, vertically centered
/// in the `parentBox`.
/// The amplitude and wavelength of the curve can be adjusted
/// by [squiggleAmplitude] and [squiggleWavelength] respectively,
/// while the current phase shift (as a factor of the wavelength) can be adjusted with [squigglePhaseFactor], this will be animated by the [SquigglySlider].
/// The thickness is defined by the [SliderThemeData.trackHeight].
/// The color is determined by the [Slider]'s enabled state
/// and the track segment's active state which are defined by:
///   [SliderThemeData.activeTrackColor],
///   [SliderThemeData.inactiveTrackColor],
///   [SliderThemeData.disabledActiveTrackColor],
///   [SliderThemeData.disabledInactiveTrackColor].
///
///
/// ![A squiggly slider widget, squiggly slider track shape.](https://github.com/hannesgith/squiggly_slider/raw/main/assets/sample.gif)
///
/// See also:
///
///  * [SquigglySlider], for the component that is meant to display this shape.
///  * [SliderThemeData], where an instance of this class is set to inform the
///    slider of the visual details of the its track.
///  * [SliderTrackShape], which can be used to create custom shapes for the
///    [Slider]'s track.
///  * [RoundedRectSliderTrackShape], for a similar track (the default for the normal [Slider]).
class SquigglySliderTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  /// Create a slider track that draws two rectangles with rounded outer edges.
  const SquigglySliderTrackShape({
    this.squiggleAmplitude = 0.0,
    this.squiggleWavelength = 0.0,
    this.squigglePhaseFactor = 1.0,
    this.phase,
    this.thumbGap,
    this.buffering,
  });

  final double squiggleAmplitude;
  final double squiggleWavelength;
  final double squigglePhaseFactor;

  /// When set, the phase factor is read from here at paint time instead of
  /// [squigglePhaseFactor], so the wave can move by repainting alone,
  /// without rebuilding the Slider.
  final ValueListenable<double>? phase;

  /// Empty space between the thumb and each side of the track. Defaults to
  /// 0.75x the thumb's width.
  final double? thumbGap;
  final SeekBufferingEffect? buffering;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) {
    assert(sliderTheme.disabledActiveTrackColor != null);
    assert(sliderTheme.disabledInactiveTrackColor != null);
    assert(sliderTheme.activeTrackColor != null);
    assert(sliderTheme.inactiveTrackColor != null);
    assert(sliderTheme.thumbShape != null);
    // If the slider [SliderThemeData.trackHeight] is less than or equal to 0,
    // then it makes no difference whether the track is painted or not,
    // therefore the painting can be a no-op.
    if (sliderTheme.trackHeight == null || sliderTheme.trackHeight! <= 0) {
      return;
    }

    // Assign the track segment paints, which are leading: active and
    // trailing: inactive.
    final ColorTween activeTrackColorTween = ColorTween(
      begin: sliderTheme.disabledActiveTrackColor,
      end: sliderTheme.activeTrackColor,
    );
    final ColorTween inactiveTrackColorTween = ColorTween(
      begin: sliderTheme.disabledInactiveTrackColor,
      end: sliderTheme.inactiveTrackColor,
    );
    final Paint activePaint = Paint()
      ..color = activeTrackColorTween.evaluate(enableAnimation)!;
    final Paint inactivePaint = Paint()
      ..color = inactiveTrackColorTween.evaluate(enableAnimation)!;
    final Paint leftTrackPaint;
    final Paint rightTrackPaint;
    switch (textDirection) {
      case TextDirection.ltr:
        leftTrackPaint = activePaint;
        rightTrackPaint = inactivePaint;
        break;
      case TextDirection.rtl:
        leftTrackPaint = inactivePaint;
        rightTrackPaint = activePaint;
        break;
    }

    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final canvas = context.canvas;
    void drawTrack() {
      final Radius trackRadius = Radius.circular(trackRect.height / 2);
      final Radius activeTrackRadius = Radius.circular(
        (trackRect.height + additionalActiveTrackHeight) / 2,
      );

      final ll = trackRect.left;
      final lt = (textDirection == TextDirection.ltr)
          ? trackRect.top - (additionalActiveTrackHeight / 2)
          : trackRect.top;
      //final lr = thumbCenter.dx;
      final thumbWidth = sliderTheme.thumbShape!
          .getPreferredSize(true, false)
          .width;

      final thumbGap = this.thumbGap ?? thumbWidth * 0.75;
      final lr = max(ll, thumbCenter.dx - thumbGap);
      final lb = (textDirection == TextDirection.ltr)
          ? trackRect.bottom + (additionalActiveTrackHeight / 2)
          : trackRect.bottom;

      final double radius = (lt - lb).abs() / 2;
      if (squiggleAmplitude == 0 || (lr - ll) < 2 * radius) {
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            ll,
            lt,
            lr,
            lb,
            topLeft: (textDirection == TextDirection.ltr)
                ? activeTrackRadius
                : trackRadius,
            bottomLeft: (textDirection == TextDirection.ltr)
                ? activeTrackRadius
                : trackRadius,
          ),
          leftTrackPaint,
        );
      } else {
        // An animated phase counts whole wave cycles, so its wrap from 1 to 0
        // is seamless at any wavelength (scaling it by the wavelength made the
        // wave jump at each wrap unless the wavelength was a whole number).
        final phase =
            this.phase?.value ?? squiggleWavelength * squigglePhaseFactor;
        final double heightCenter = (lt + lb) / 2;
        final double startX = ll + radius;
        final double endX = lr - radius;
        final double totalLength = endX - startX;

        // Pixels per point - the curve's resolution. A gentle sine wave looks
        // identical well below one point per pixel; this runs on every paint
        // while the wave animates, so the point count (and the sin() call and
        // Offset allocation behind each one) directly sets that per-frame cost.
        const ppp = 3.0;
        canvas.drawPoints(
          PointMode.polygon,
          List.generate((totalLength / ppp).ceil() + 1, (index) {
            final double xOff = index * ppp;
            final double x = min(endX, startX + xOff);
            final double easeLength = squiggleWavelength * 3;
            final double easeFactor = (xOff < easeLength
                ? xOff / easeLength
                : xOff > totalLength - easeLength
                ? (totalLength - xOff) / easeLength
                : 1);
            return Offset(
              x,
              heightCenter +
                  (sin(x / squiggleWavelength + phase * 2 * pi) *
                          squiggleAmplitude) *
                      easeFactor.clamp(0.0, 1.0),
            );
          }),
          Paint()
            ..color = leftTrackPaint.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = (lt - lb).abs()
            ..strokeCap = StrokeCap.round,
        );
      }

      final rr = min(trackRect.right, thumbCenter.dx + thumbGap);
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          rr,
          (textDirection == TextDirection.rtl)
              ? trackRect.top - (additionalActiveTrackHeight / 2)
              : trackRect.top,
          trackRect.right,
          (textDirection == TextDirection.rtl)
              ? trackRect.bottom + (additionalActiveTrackHeight / 2)
              : trackRect.bottom,
          topRight: (textDirection == TextDirection.rtl)
              ? activeTrackRadius
              : trackRadius,
          bottomRight: (textDirection == TextDirection.rtl)
              ? activeTrackRadius
              : trackRadius,
        ),
        rightTrackPaint,
      );

      final bool showSecondaryTrack =
          (secondaryOffset != null) &&
          ((textDirection == TextDirection.ltr)
              ? (secondaryOffset.dx > thumbCenter.dx)
              : (secondaryOffset.dx < thumbCenter.dx));

      if (showSecondaryTrack) {
        final ColorTween secondaryTrackColorTween = ColorTween(
          begin: sliderTheme.disabledSecondaryActiveTrackColor,
          end: sliderTheme.secondaryActiveTrackColor,
        );
        final Paint secondaryTrackPaint = Paint()
          ..color = secondaryTrackColorTween.evaluate(enableAnimation)!;
        if (textDirection == TextDirection.ltr) {
          final startX = min(trackRect.right, thumbCenter.dx + thumbGap);
          final endX = min(trackRect.right, secondaryOffset.dx);
          if (endX > startX) {
            canvas.drawRRect(
              RRect.fromLTRBAndCorners(
                startX,
                trackRect.top,
                endX,
                trackRect.bottom,
                topRight: trackRadius,
                bottomRight: trackRadius,
              ),
              secondaryTrackPaint,
            );
          }
        } else {
          final startX = max(trackRect.left, secondaryOffset.dx);
          final endX = max(trackRect.left, thumbCenter.dx - thumbGap);
          if (endX > startX) {
            canvas.drawRRect(
              RRect.fromLTRBAndCorners(
                startX,
                trackRect.top,
                endX,
                trackRect.bottom,
                topLeft: trackRadius,
                bottomLeft: trackRadius,
              ),
              secondaryTrackPaint,
            );
          }
        }
      }
    }

    if (buffering case final effect?) {
      effect.paintLinear(
        canvas,
        trackRect,
        drawTrack,
        reverse: textDirection == TextDirection.rtl,
      );
    } else {
      drawTrack();
    }
  }
}
