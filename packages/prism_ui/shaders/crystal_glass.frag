#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

// Compact 40-float uniform layout (160 bytes) so it runs natively on both
// Impeller and Skia (SkRuntimeEffect 1024-byte uniform cap).
uniform vec2 uSize;      // Atlas texture dimensions in pixels.
uniform vec4 uFrame;     // Glass-local origin & scale of FlutterFragCoord.
uniform vec4 uSample;    // Atlas sampling origin & scale in glass dp.
uniform vec4 uClamp;     // Atlas valid pixel clamp bounds.
uniform vec4 uVeil;      // Straight-alpha modal veil color.
uniform vec4 uShape;     // width, height, bevel (refractionHeight), cornerRadius.
uniform vec4 uOptics;    // refractionAmount, saturation, brightness, dispersion.
uniform vec4 uTint;      // Straight-alpha glass surface tint.
uniform vec4 uLight;     // diagonalRim, rimWidth, topRim, endShade.
uniform vec4 uGlow;      // glowCenter.xy, glowStrength, glowReach.
uniform vec2 uGlowMeta;  // glowWash, isLens (>0.5 enables chromatic dispersion).
uniform sampler2D uTexture;

out vec4 fragColor;

const vec3 kLuma = vec3(0.2126, 0.7152, 0.0722);
const float kEndShade = 3.0;

vec4 veiled(vec4 color) {
  return color * (1.0 - uVeil.a) + vec4(uVeil.rgb * uVeil.a, uVeil.a);
}

vec4 sampleGlass(vec2 point) {
  vec2 pixel = (point - uSample.xy) / uSample.zw;
  return texture(
    uTexture,
    clamp(pixel, uClamp.xy, min(uClamp.zw, uSize - 0.5)) / uSize
  );
}

float sdRoundedRect(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - (halfSize - vec2(radius));
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

vec2 gradSdRoundedRect(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - (halfSize - vec2(radius));
  vec2 s = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
  if (q.x >= 0.0 || q.y >= 0.0) {
    vec2 m = max(q, 0.0);
    float len = length(m);
    return len > 1e-5 ? s * (m / len) : s * vec2(1.0, 0.0);
  }
  float gradX = step(q.y, q.x);
  return s * vec2(gradX, 1.0 - gradX);
}

float circleMap(float x) {
  float c = clamp(x, 0.0, 1.0);
  return 1.0 - sqrt(max(0.0, 1.0 - c * c));
}

void main() {
  vec2 point = uFrame.xy + FlutterFragCoord().xy * uFrame.zw;
  vec2 halfSize = uShape.xy * 0.5;
  float halfMinor = max(min(halfSize.x, halfSize.y), 1.0);
  vec2 centered = point - halfSize;
  float radius = min(uShape.w, halfMinor);

  float sd = sdRoundedRect(centered, halfSize, radius);
  float inset = max(-sd, 0.0);
  float gradRadius = min(radius * 1.4, halfMinor);
  vec2 normal = gradSdRoundedRect(centered, halfSize, gradRadius);

  float bevel = min(uShape.z, halfMinor * 0.85);
  bool raisedLens = uGlowMeta.y > 0.5;
  vec2 shift = vec2(0.0);
  if (bevel > 0.01 && abs(uOptics.x) > 0.01 && inset < bevel) {
    if (uOptics.x < 0.0) {
      // Outward raised droplet profile.
      float mag = -uOptics.x;
      shift = normal * mag * smoothstep(0.0, bevel, inset)
          * (1.0 - smoothstep(bevel, halfMinor, inset));
    } else {
      // Convex pill rim refraction (Android_16_Weibo circleMap profile).
      float d = circleMap(1.0 - inset / bevel) * min(uOptics.x, halfMinor * 1.45);
      shift = -normal * d;
    }
  }

  vec2 refracted = point + shift;
  vec4 base;
  if (uOptics.w > 0.01 && bevel > 0.01 && inset < bevel) {
    // 7-band spectral chromatic aberration along the refracted edge.
    float quad = (centered.x * centered.y) / max(halfSize.x * halfSize.y, 1.0);
    vec2 disp = shift * uOptics.w * (0.45 + 0.55 * abs(quad));
    if (dot(disp, disp) < 1e-4) {
      disp = normal.yx * uOptics.w * 0.8 * (1.0 - inset / bevel);
    }
    vec4 colorSum = vec4(0.0);
    vec4 red = sampleGlass(refracted + disp);
    colorSum.r += red.r / 3.5;
    colorSum.a += red.a / 7.0;

    vec4 orange = sampleGlass(refracted + disp * (2.0 / 3.0));
    colorSum.r += orange.r / 3.5;
    colorSum.g += orange.g / 7.0;
    colorSum.a += orange.a / 7.0;

    vec4 yellow = sampleGlass(refracted + disp * (1.0 / 3.0));
    colorSum.r += yellow.r / 3.5;
    colorSum.g += yellow.g / 3.5;
    colorSum.a += yellow.a / 7.0;

    vec4 green = sampleGlass(refracted);
    colorSum.g += green.g / 3.5;
    colorSum.a += green.a / 7.0;

    vec4 cyan = sampleGlass(refracted - disp * (1.0 / 3.0));
    colorSum.g += cyan.g / 3.5;
    colorSum.b += cyan.b / 3.0;
    colorSum.a += cyan.a / 7.0;

    vec4 blue = sampleGlass(refracted - disp * (2.0 / 3.0));
    colorSum.b += blue.b / 3.0;
    colorSum.a += blue.a / 7.0;

    vec4 purple = sampleGlass(refracted - disp);
    colorSum.r += purple.r / 7.0;
    colorSum.b += purple.b / 3.0;
    colorSum.a += purple.a / 7.0;

    base = colorSum;
  } else {
    base = sampleGlass(refracted);
  }

  base = veiled(base);
  float alpha = base.a;
  vec3 color = base.rgb / max(alpha, 1e-4);
  color = mix(vec3(dot(color, kLuma)), color, uOptics.y) * uOptics.z;
  color *= 1.0 - uLight.w * abs(normal.x) * exp(-inset / kEndShade);

  float cover = uTint.a;
  float coverage = alpha * (1.0 - cover) + cover;
  vec3 glass = color * alpha * (1.0 - cover) + uTint.rgb * cover;

  // Optional top/bottom specular rim (for lifted droplet lens).
  if (uLight.z > 0.0) {
    float facing = raisedLens
        ? smoothstep(0.55, 0.95, abs(normal.y))
        : normal.y * normal.y;
    float band = 1.0 - smoothstep(0.0, max(uLight.y, 0.8), inset);
    float shine = min(uLight.z * facing * band, 1.0);
    glass += (vec3(coverage) - glass) * shine;
  }

  // 45-degree directional specular rim (Android_16_Weibo Highlight.Default feel).
  if (uLight.x > 0.0) {
    float diagWidth = max(uLight.y, 0.9);
    float diagBand = 1.0 - smoothstep(0.0, diagWidth, inset);
    float diagDot = abs(dot(normal, vec2(0.70710678, 0.70710678)));
    float diagShine = uLight.x * diagBand * (0.20 + 0.80 * diagDot);
    glass += vec3(coverage) * diagShine;
  }

  // Interactive finger touch glow.
  if (uGlow.z > 0.0) {
    vec2 toGlow = point - uGlow.xy;
    float reach = max(uGlow.w * uGlow.w, 1.0);
    glass += uGlow.z * coverage
        * mix(exp(-dot(toGlow, toGlow) / reach), 1.0, uGlowMeta.x);
  }

  fragColor = vec4(min(glass, vec3(coverage)), coverage);
}
