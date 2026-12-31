// The Now Playing cover swipe: shows the next song on one side of a soft,
// bending edge. Drawn as a mask over that song's picture.
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;
uniform float uDir; // 1: revealed from the right, -1: from the left
// The edge from top to bottom, x as a share of the width: 9 points and one
// beyond each end, joined by a cubic B-spline.
uniform float uEdge[11];

out vec4 fragColor;

const float SOFT = 0.095; // half the width of the gradient

float knot(float t) {
  t = abs(t);
  if (t < 1.0) return 2.0 / 3.0 - t * t + 0.5 * t * t * t;
  if (t < 2.0) return (2.0 - t) * (2.0 - t) * (2.0 - t) / 6.0;
  return 0.0;
}

void main() {
  vec2 p = FlutterFragCoord().xy / uSize;
  float y = p.y * 8.0 + 1.0;
  float x = 0.0, below = 0.0;
  for (int i = 0; i < 11; i++) {
    x += uEdge[i] * knot(y - float(i));
    below += uEdge[i] * knot(y + 0.05 - float(i));
  }
  float slope = (below - x) * 160.0 * uSize.x / uSize.y;
  float d = (p.x - x) * uDir / sqrt(1.0 + slope * slope);
  fragColor = vec4(smoothstep(-SOFT, SOFT, d));
}
