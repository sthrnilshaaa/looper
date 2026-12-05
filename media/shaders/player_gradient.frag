// Animated player gradient shader: vertical base gradient + 5 elliptical
// soft blobs + per-pixel triangular dithering before 8-bit quantization.
// Replaces 1/4-res offscreen image baking + sparse grain overlay, which
// produced 8-bit contour banding on Mali GPUs / non-dithered displays.
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uDarkness;
uniform vec3 uBaseTop;
uniform vec3 uBaseBottom;

// Each blob:
//   PosRot = (centerX, centerY, cos(-angle), sin(-angle))
//   InvR   = (1 / rx, 1 / ry)
//   Color  = (r, g, b, strength)
uniform vec4 uBlob0PosRot;
uniform vec2 uBlob0InvR;
uniform vec4 uBlob0Color;

uniform vec4 uBlob1PosRot;
uniform vec2 uBlob1InvR;
uniform vec4 uBlob1Color;

uniform vec4 uBlob2PosRot;
uniform vec2 uBlob2InvR;
uniform vec4 uBlob2Color;

uniform vec4 uBlob3PosRot;
uniform vec2 uBlob3InvR;
uniform vec4 uBlob3Color;

uniform vec4 uBlob4PosRot;
uniform vec2 uBlob4InvR;
uniform vec4 uBlob4Color;

out vec4 fragColor;

vec3 applyBlob(vec3 col, vec2 fragCoord, vec4 posRot, vec2 invR, vec4 blobCol) {
  vec2 d = fragCoord - posRot.xy;
  vec2 rot = vec2(
    d.x * posRot.z - d.y * posRot.w,
    d.x * posRot.w + d.y * posRot.z
  );
  vec2 local = rot * invR;
  float d2 = dot(local, local);
  float t = clamp(1.0 - d2, 0.0, 1.0);
  float falloff = t * t;
  return mix(col, blobCol.rgb, falloff * blobCol.a);
}

// Interleaved Gradient Noise (Jorge Jimenez) for triangular dithering.
float ign(vec2 p) {
  return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

void main() {
  vec2 fragCoord = FlutterFragCoord().xy;
  float v = clamp(fragCoord.y / max(uSize.y, 1.0), 0.0, 1.0);

  vec3 col = mix(uBaseTop, uBaseBottom, v);
  col = applyBlob(col, fragCoord, uBlob0PosRot, uBlob0InvR, uBlob0Color);
  col = applyBlob(col, fragCoord, uBlob1PosRot, uBlob1InvR, uBlob1Color);
  col = applyBlob(col, fragCoord, uBlob2PosRot, uBlob2InvR, uBlob2Color);
  col = applyBlob(col, fragCoord, uBlob3PosRot, uBlob3InvR, uBlob3Color);
  col = applyBlob(col, fragCoord, uBlob4PosRot, uBlob4InvR, uBlob4Color);

  col *= (1.0 - clamp(uDarkness, 0.0, 1.0));

  // Triangular dither (+ subtle film grain) right before 8-bit output.
  float tri = ign(fragCoord) - ign(fragCoord + vec2(17.0, 31.0));
  col += vec3(tri * 0.015);

  fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
