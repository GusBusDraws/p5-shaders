//  __  __     ______   __     __         ______
// /\ \/\ \   /\__  _\ /\ \   /\ \       /\  ___\
// \ \ \_\ \  \/_/\ \/ \ \ \  \ \ \____  \ \___  \
//  \ \_____\    \ \_\  \ \_\  \ \_____\  \/\_____\
//   \/_____/     \/_/   \/_/   \/_____/   \/_____/
//

// Standard GLSL pseudo-random function
// Helpful dscription: https://www.davepagurek.com/blog/shader-random/
float random(vec2 uv) {
  return fract(
    sin(dot(uv, vec2(12.9898, 78.233)))
    * 43758.5453123
  );
}


vec4 sampleImage(
  sampler2D tex,
  vec2 uv,
  float texAspect,
  float canvasAspect,
  int fitMode,
  vec2 offset
) {
  // fitMode:
  // - 0: Contain
  // - 1: Fit height
  // - 2: Fit width
  vec2 scale = vec2(1.0);

  // Calculate UV scaling
  if (fitMode == 0) {
    // Contain
    if (texAspect > canvasAspect) {
      scale.y = texAspect / canvasAspect;
    } else {
      scale.x = canvasAspect / texAspect;
    }
  } else if (fitMode == 1) {
    // Fit height
    scale.x = canvasAspect / texAspect;
  } else if (fitMode == 2) {
    // Fit width
    scale.y = texAspect / canvasAspect;
  }

  // Apply scaling and positioning
  vec2 adjustedUV = (uv - 0.5 - offset) * scale + 0.5;

  // Transparent outside image bounds (contain only)
  if (fitMode == 0) {
    if (
      adjustedUV.x < 0.0 || adjustedUV.x > 1.0 ||
      adjustedUV.y < 0.0 || adjustedUV.y > 1.0
    ) {
      return vec4(0.0);
    }
  }

  return texture2D(tex, adjustedUV);
}


vec3 rgbToHsv(vec3 c) {
  vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);

  vec4 p = mix(
    vec4(c.bg, K.wz),
    vec4(c.gb, K.xy),
    step(c.b, c.g)
  );

  vec4 q = mix(
    vec4(p.xyw, c.r),
    vec4(c.r, p.yzx),
    step(p.x, c.r)
  );

  float d = q.x - min(q.w, q.y);
  float e = 1.0e-10;

  return vec3(
    abs(q.z + (q.w - q.y) / (6.0 * d + e)),
    d / (q.x + e),
    q.x
  );
}
