// Artwork visualizer "Mirror": the cover folded into an endless tunnel. In
// log-polar space every ring is the same cover again, so it never ends.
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

uniform float uFoldA;
uniform float uFoldB;
uniform float uWipe;
uniform float uZoom;
uniform float uTwirl;
uniform sampler2D uCover;
uniform sampler2D uTiny;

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

vec3 look(vec2 p, float folds) {
  float r = max(length(p), 1e-3);
  float part = 3.14159265 / folds;
  float lr = log(r) + (band(r * 0.62) - 0.25) * 0.2 * uOn;
  float a = (atan(p.y, p.x) + lr * uTwirl + uFlow * 0.06) / part;
  float z = lr / part - uZoom;
  vec2 uv = vec2(abs(mod(a, 2.0) - 1.0), abs(mod(z, 2.0) - 1.0));
  // One tile's size in pixels decides between the cover and its small copy.
  float tile = r * part * min(uSize.x, uSize.y) * 0.5;
  vec3 c = mix(texture(uTiny, uv).rgb, texture(uCover, uv).rgb, smoothstep(24.0, 90.0, tile));
  float w = 1.6 / tile;
  float edge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
  float seam = 1.0 - smoothstep(0.0, w * 2.0, edge);
  float ring = floor(z);
  c *= 0.68 + 0.16 * cos(ring * 3.14159265) + 0.5 * band(fract(ring * 0.381)) * uOn;
  c += pal(fract(ring * 0.27)) * seam * (0.1 + 0.75 * uBeat);
  return c * smoothstep(0.015, 0.42, r);
}

void main() {
  vec2 p = centred();
  float r = length(p);
  float e = uWipe * 2.9;
  vec3 c = r < e ? look(p, uFoldB) : look(p, uFoldA);
  if (uWipe > 0.0) c += pal(0.5) * exp(-abs(r - e) * 26.0);
  // The voice lights the end of the tunnel.
  c += pal(uVoice) * exp(-r * r * (60.0 - 42.0 * uVoice)) * (0.35 * uBass + 0.65 * uVoice);
  fragColor = vec4(clamp(c + dither(), 0.0, 1.0), 1.0);
}
