//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//
//  __  __     ______   __     __         ______    //
// /\ \/\ \   /\__  _\ /\ \   /\ \       /\  ___\   //
// \ \ \_\ \  \/_/\ \/ \ \ \  \ \ \____  \ \___  \  //
//  \ \_____\    \ \_\  \ \_\  \ \_____\  \/\_____\ //
//   \/_____/     \/_/   \/_/   \/_____/   \/_____/ //
//                                                  //
//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//\\//

float random(vec2 uv) {
  // Standard GLSL pseudo-random function
  // Helpful description: https://www.davepagurek.com/blog/shader-random/
  // --------------------------------------------------------------------
  return fract(
    sin(dot(uv, vec2(12.9898, 78.233)))
    * 43758.5453123
  );
}


float randomCell(vec2 cell, float seed, float density) {
  float sample = random(cell + seed);
  return step(1.0 - density, sample);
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


vec3 rgbToHsv(vec3 texel) {
  // Convert an RGB image to HSV (hue, saturation, value) space.
  // -----------------------------------------------------------
  vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);

  vec4 p = mix(
    vec4(texel.bg, k.wz),
    vec4(texel.gb, k.xy),
    step(texel.b,  texel.g)
  );

  vec4 q = mix(
    vec4(p.xyw,   texel.r),
    vec4(texel.r, p.yzx),
    step(p.x,     texel.r)
  );

  float d = q.x - min(q.w, q.y);
  float e = 1.0e-10;

  return vec3(
    abs(q.z + (q.w - q.y) / (6.0 * d + e)),
    d / (q.x + e),
    q.x
  );
}


vec3 hsvToRgb(vec3 texel) {
  vec4 k = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);

  vec3 p = abs(
    fract(texel.xxx + k.xyz) * 6.0 - k.www
  );

  return texel.z * mix(
    k.xxx,
    clamp(p - k.xxx, 0.0, 1.0),
    texel.y
  );
}


float getLuminance(sampler2D tex, vec2 coord, vec2 offset) {
  // Get luminance using RGB visual brightness weights.
  // --------------------------------------------------
  vec3 rgb = texture2D(tex, coord + offset).rgb;
  return dot(rgb, vec3(0.2126, 0.7152, 0.0722));
}


float sobel(sampler2D tex, vec2 coord, vec2 texelSize, float threshold) {
  // Perform edge detection on an image using the Sobel filter.
  // ----------------------------------------------------------
  // Get luminance value for each neighbor
  float topLeft      = getLuminance(tex, coord, vec2(-texelSize.x, -texelSize.y));
  float topCenter    = getLuminance(tex, coord, vec2( 0.0,         -texelSize.y));
  float topRight     = getLuminance(tex, coord, vec2( texelSize.x, -texelSize.y));
  float midLeft      = getLuminance(tex, coord, vec2(-texelSize.x,  0.0));
  float midRight     = getLuminance(tex, coord, vec2( texelSize.x,  0.0));
  float bottomLeft   = getLuminance(tex, coord, vec2(-texelSize.x,  texelSize.y));
  float bottomCenter = getLuminance(tex, coord, vec2( 0.0,          texelSize.y));
  float bottomRight  = getLuminance(tex, coord, vec2( texelSize.x,  texelSize.y));

  // Apply Sobel kernels for horizontal (gx) and vertical (gy) gradients
  float gx = (
    -topLeft - 2.0 * midLeft  - bottomLeft +
    topRight + 2.0 * midRight + bottomRight
  );
  float gy = (
    -topLeft   - 2.0 * topCenter    - topRight +
    bottomLeft + 2.0 * bottomCenter + bottomRight
  );

  // Calculate gradient magnitude
  float edge = length(vec2(gx, gy));

  // Threshold with step to clean up noise
  // edge = smoothstep(0.2, 0.5, edge);
  if (threshold > 0.0) {
    edge = step(threshold, edge);
  }

  return edge;
}


vec3 posterize(vec3 texel, float levels) {
  vec3 posterized = floor(texel.rgb * levels) / (levels - 1.0);
  posterized = clamp(texel.rgb, 0.0, 1.0);
  return posterized;
}
