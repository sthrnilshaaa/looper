// Artwork visualizer "Ferrofluid": a ball of magnetic liquid, one spike per
// slice of the sound.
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

uniform float uSpikes;
uniform float uMelt;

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

const float TAU = 6.2831853;
const float PHI = 1.6180339887;

// Height of the nearest spikes on a Fibonacci sphere (Keinert et al. 2015),
// low notes at the front.
float spikes(vec3 p) {
  float k = max(2.0, floor(log2(uSpikes * TAU * 0.5 * 2.2360680 * max(1e-4, 1.0 - p.z * p.z)) / log2(PHI + 1.0)));
  float fk = pow(PHI, k) / 2.2360680;
  vec2 f = vec2(floor(fk + 0.5), floor(fk * PHI + 0.5));
  vec2 ka = 2.0 * f / uSpikes;
  vec2 kb = TAU * (fract((f + 1.0) * PHI) - (PHI - 1.0));
  float det = ka.y * kb.x - ka.x * kb.y;
  vec2 q = vec2(atan(p.y, p.x), p.z - 1.0 + 1.0 / uSpikes);
  vec2 c = floor(vec2(ka.y * q.x + kb.y * q.y, -ka.x * q.x - kb.x * q.y) / det);
  float spacing = sqrt(2.0 * TAU / uSpikes) * 0.62;
  float h = 0.0;
  for (int s = 0; s < 4; s++) {
    float fs = float(s);
    vec2 corner = vec2(mod(fs, 2.0), floor(fs * 0.5));
    float i = clamp(dot(f, corner + c), 0.0, uSpikes - 1.0);
    float a = TAU * fract(i * PHI);
    float z = 1.0 - (2.0 * i + 1.0) / uSpikes;
    float r = sqrt(max(0.0, 1.0 - z * z));
    float x = length(vec3(cos(a) * r, sin(a) * r, z) - p) / spacing;
    float b = band(i / uSpikes * 1.25);
    h = max(h, (0.02 + b * b * 0.5) * exp(-2.5 * (sqrt(x * x + 0.02) - 0.14)));
  }
  return h;
}

vec3 turn(vec3 n, vec4 r) {
  n = vec3(n.x, r.z * n.y + r.w * n.z, -r.w * n.y + r.z * n.z);
  return vec3(r.x * n.x - r.y * n.z, n.y, r.y * n.x + r.x * n.z);
}

float map(vec3 p, vec4 r) {
  float l = length(p);
  vec3 n = p / l;
  float lobe = 0.05 * sin(n.x * 3.0 + uFlow * 0.9) * sin(n.y * 2.6 - uFlow * 0.7) +
               0.035 * sin(n.z * 4.0 + n.x * 2.0 + uFlow * 1.1);
  // The voice makes the whole ball swell.
  return l - 0.58 - 0.06 * uBass - 0.07 * uVoice - lobe * (0.6 + uMelt) -
         spikes(turn(n, r)) * uOn * (1.0 - uMelt);
}

vec3 env(vec3 d, float strip) {
  vec3 c = uDeep * 0.35 * (1.0 + d.y);
  c += vec3(strip) * (1.0 - smoothstep(0.0, 0.1, abs(d.y - 0.62))) * (1.0 - smoothstep(0.2, 0.9, abs(d.x)));
  c += uPal0 * uPal0 * smoothstep(-0.1, 0.8, -d.x + d.y * 0.25) * 2.6;
  c += uPal1 * uPal1 * smoothstep(-0.05, 0.8, d.x - d.y * 0.1) * 2.6;
  c += uPal2 * uPal2 * smoothstep(0.2, 0.9, -d.y) * 2.2;
  return c;
}

void main() {
  vec2 q = centred();
  float ry = uFlow * 0.16;
  float rx = 0.35 * sin(uFlow * 0.11);
  vec4 r = vec4(cos(ry), sin(ry), cos(rx), sin(rx));
  vec3 ro = vec3(0.0, 0.0, 3.6);
  vec3 rd = normalize(vec3(q, -3.3));
  vec3 col = uDeep * max(0.0, 0.95 - 0.55 * length(q * vec2(1.0, 0.8))) +
             mix(uPal0, uPal1, clamp(q.x * 0.5 + 0.5, 0.0, 1.0)) * 0.34 * exp(-dot(q, q) * 0.9) *
                 (0.3 + uEnergy * 0.5 + uBeat * 0.2 + uVoice * 0.25);
  float b = dot(ro, rd);
  float disc = b * b - dot(ro, ro) + 1.44;
  if (disc > 0.0) {
    float t = -b - sqrt(disc);
    float end = -b + sqrt(disc);
    float d = 1.0;
    for (int i = 0; i < 48; i++) {
      d = map(ro + rd * t, r);
      if (d < 0.003 || t > end) break;
      t += d * 0.6;
    }
    if (d < 0.008 && t < end) {
      vec3 p = ro + rd * t;
      vec2 e = vec2(0.007, -0.007);
      vec3 n = normalize(e.xyy * map(p + e.xyy, r) + e.yyx * map(p + e.yyx, r) +
                         e.yxy * map(p + e.yxy, r) + e.xxx * map(p + e.xxx, r));
      float l = length(p);
      float fr = pow(1.0 - max(0.0, dot(n, -rd)), 4.0);
      float tip = smoothstep(0.72, 1.1, l);
      col = env(reflect(rd, n), 1.5 * (1.0 - smoothstep(0.74, 0.92, l))) * (0.72 + 0.8 * fr) *
                mix(0.6, 1.0, smoothstep(0.55, 0.8, l)) +
            pal(band(0.1)) * tip * (0.3 + 0.9 * uBeat);
    }
  }
  fragColor = vec4(clamp(col / (1.0 + col * 0.22) + dither(), 0.0, 1.0), 1.0);
}
