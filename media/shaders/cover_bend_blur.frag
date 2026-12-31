// The Now Playing cover swipe: blurs what is behind it near the bending edge
// (see cover_bend_mask.frag), so the two covers melt into each other.
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;   // set by the engine
uniform float uRadius; // strongest blur, in pixels
uniform float uTwo;    // 1 when a second edge is still on its way out
uniform float uEdgeA[11];
uniform float uEdgeB[11];
uniform sampler2D uScene;

out vec4 fragColor;

const float REACH = 0.2; // how far from the edge it blurs, share of the width

float knot(float t) {
  t = abs(t);
  if (t < 1.0) return 2.0 / 3.0 - t * t + 0.5 * t * t * t;
  if (t < 2.0) return (2.0 - t) * (2.0 - t) * (2.0 - t) / 6.0;
  return 0.0;
}

void main() {
  vec2 p = FlutterFragCoord().xy / uSize;
  float y = p.y * 8.0 + 1.0;
  float a = 0.0, b = 0.0;
  for (int i = 0; i < 11; i++) {
    float k = knot(y - float(i));
    a += uEdgeA[i] * k;
    b += uEdgeB[i] * k;
  }
  float near = max(1.0 - abs(p.x - a) / REACH,
                   uTwo * (1.0 - abs(p.x - b) / REACH));
  float r = uRadius * smoothstep(0.0, 1.0, near);
  // No y flip for OpenGL, whatever ImageFilter.shader's docs say: the engine
  // flips by itself since Flutter 3.45, and a second flip put the cover upside
  // down behind the controls.
  vec2 uv = p;
  if (r < 0.5) {
    fragColor = texture(uScene, uv);
  } else {
    vec4 sum = vec4(0.0);
    float weight = 0.0;
    for (int i = 0; i < 20; i++) {
      float f = (float(i) + 0.5) / 20.0;
      float angle = float(i) * 2.39996;
      float g = exp(-2.0 * f);
      vec2 at = uv + vec2(cos(angle), sin(angle)) * sqrt(f) * r / uSize;
      sum += g * texture(uScene, clamp(at, vec2(0.001), vec2(0.999)));
      weight += g;
    }
    fragColor = sum / weight;
  }
}
