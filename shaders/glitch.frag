#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uStrength;
uniform float uSeed;
uniform sampler2D uTexture;

out vec4 fragColor;

float Hash(float x) {
  return fract(sin(x * 91.3458 + uSeed * 17.13) * 43758.5453);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float band = floor(uv.y * 28.0);
  float torn = step(0.55, Hash(band + 3.0));
  float shift = (Hash(band) - 0.5) * 0.18 * uStrength * torn;
  float split = 0.015 * uStrength;
  vec2 at = vec2(uv.x + shift, uv.y);
  vec4 color = texture(uTexture, at);
  float red = texture(uTexture, at + vec2(split, 0.0)).r;
  float blue = texture(uTexture, at - vec2(split, 0.0)).b;
  float flicker = 1.0 - uStrength * 0.7 * step(0.6, Hash(floor(uSeed)));
  fragColor = vec4(red, color.g, blue, color.a) * flicker;
}
