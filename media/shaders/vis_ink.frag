// Artwork visualizer "Ink": drops in a marbling tank. Each drop pushes all
// older ink aside without mixing (Lu, Jaffer et al., Mathematical Marbling).
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;
uniform float uFlow;
uniform float uOn;
uniform float uBass;
uniform float uBeat;
uniform float uEnergy;
uniform float uVoice;
uniform vec4 uBands0;
uniform vec4 uBands1;
uniform vec4 uBands2;
uniform vec4 uBands3;
uniform vec3 uPal0;
uniform vec3 uPal1;
uniform vec3 uPal2;
uniform vec3 uPal3;
uniform vec3 uDeep;

// Newest first. Drop: centre, radius, twist; radius 0 = unused.
uniform vec4 uDrops[36];
uniform vec4 uInks[36];

out vec4 fragColor;

// The 16 bands at u in [0, 1], blended between neighbours. Weights instead of
// an array index, which GLES and SkSL fragment shaders do not allow.
float band(float u) {
  float p = clamp(u, 0.0, 1.0) * 15.0;
  vec4 at = vec4(0.0, 1.0, 2.0, 3.0);
  return dot(uBands0, max(vec4(0.0), 1.0 - abs(p - at))) +
         dot(uBands1, max(vec4(0.0), 1.0 - abs(p - at - 4.0))) +
         dot(uBands2, max(vec4(0.0), 1.0 - abs(p - at - 8.0))) +
         dot(uBands3, max(vec4(0.0), 1.0 - abs(p - at - 12.0)));
}

vec3 pal(float u) {
  vec4 w = max(vec4(0.0), 1.0 - abs(clamp(u, 0.0, 1.0) * 3.0 - vec4(0.0, 1.0, 2.0, 3.0)));
  return uPal0 * w.x + uPal1 * w.y + uPal2 * w.z + uPal3 * w.w;
}

// The short side spans -1..1, y up.
vec2 centred() {
  vec2 p = (FlutterFragCoord().xy * 2.0 - uSize) / min(uSize.x, uSize.y);
  return vec2(p.x, -p.y);
}

float dither() {
  return (fract(sin(dot(FlutterFragCoord().xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) / 255.0;
}

vec3 tank(vec2 p) {
  p += 0.035 * vec2(sin(p.y * 2.3 + uFlow * 0.5), cos(p.x * 2.1 - uFlow * 0.4));
  vec3 col = uDeep;
  float open = 1.0;
  for (int i = 0; i < 36; i++) {
    vec4 d = uDrops[i];
    if (open > 0.5 && d.z > 0.0) {
      vec2 v = p - d.xy;
      float l = dot(v, v);
      float r2 = d.z * d.z;
      if (l < r2) {
        float k = sqrt(l) / d.z;
        col = uInks[i].rgb * (0.84 + 0.16 * (1.0 - smoothstep(0.55, 1.0, k))) +
              0.1 * smoothstep(0.90, 0.97, k) * (1.0 - smoothstep(0.97, 1.0, k));
        open = 0.0;
      } else {
        v *= sqrt(1.0 - r2 / l);
        float a = d.w * exp(-sqrt(l) * 1.6);
        float c = cos(a);
        float s = sin(a);
        p = d.xy + vec2(c * v.x - s * v.y, s * v.x + c * v.y);
      }
    }
  }
  return col;
}

void main() {
  vec2 p = centred();
  float px = 0.5 / min(uSize.x, uSize.y);
  vec3 c = 0.5 * (tank(p + px * vec2(1.0, 0.5)) + tank(p - px * vec2(1.0, 0.5)));
  fragColor = vec4(clamp(c + dither(), 0.0, 1.0), 1.0);
}
