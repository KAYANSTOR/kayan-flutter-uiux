#include <flutter/runtime_effect.glsl>
uniform vec2 uSize;
uniform float uPhase;
uniform vec3 uA;
uniform vec3 uB;
uniform vec3 uC;
out vec4 fragColor;
void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 p1 = vec2(0.15 + 0.08 * sin(uPhase), 0.18);
  vec2 p2 = vec2(0.85, 0.30 + 0.12 * cos(uPhase));
  vec2 p3 = vec2(0.50, 0.88);
  float w1 = exp(-5.0 * dot(uv - p1, uv - p1));
  float w2 = exp(-5.0 * dot(uv - p2, uv - p2));
  float w3 = exp(-5.0 * dot(uv - p3, uv - p3));
  vec3 color = (uA * w1 + uB * w2 + uC * w3) / max(w1 + w2 + w3, 0.001);
  fragColor = vec4(color, 1.0);
}
