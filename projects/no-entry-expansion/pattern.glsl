varying vec2 vTexCoord;
uniform float uFrame;
uniform float uWidth;
uniform float uHeight;
uniform sampler2D uTexturePhoto;

void main() {

  float nStripes = 2.0;
  float colorWidth = 20.0;

  vec4 texelPhoto = texture2D(uTexturePhoto, vTexCoord);
  vec3 hsv = rgbToHsv(texelPhoto.rgb);
  vec3 hue = vec3(hsv.x, 1.0, 1.0);
  vec3 hueRgb = hsvToRgb(hue);
  vec3 val = vec3(1.0, 1.0, hsv.z);
  vec3 valRgb = hsvToRgb(val);
  // Output color
  vec3 color = vec3(0.0);
  if (hsv.z < 0.25) {
    color.rgb = valRgb.rgb;
  }

  // Calculate stripe locations
  // --------------------------
  float tolerance = 0.0001;
  // Forward stripe
  float coordForwardStripe = floor(
    (vTexCoord.x + 0.5*vTexCoord.y)*uWidth/colorWidth -
    uFrame*nStripes/colorWidth
  ) / nStripes;
  float xForwardStripe = mod(coordForwardStripe, 1.0);
  // Backward stripe
  float coordBackStripe = floor(
    (vTexCoord.x - 0.5*vTexCoord.y)*uWidth/colorWidth -
    uFrame*nStripes/colorWidth
  ) / nStripes;
  float xBackStripe = mod(coordBackStripe, 1.0);

  // Red/Yellow stripes
  // ------------------
  float upperRedYellowSlope = -0.015;
  float upperRedYellowBound = upperRedYellowSlope*(vTexCoord.x) + 0.3955;
  float midRedYellowSlope = -0.016;
  float midRedYellowBound = midRedYellowSlope*(vTexCoord.x) + 0.425;
  float lowerRedYellowSlope = -0.017;
  float lowerRedYellowBound = lowerRedYellowSlope*(vTexCoord.x) + 0.457;
  // Create the mask for the top of the Red Yellow stripes
  float upperRedYellowMask = 0.0;
  if (vTexCoord.y > upperRedYellowBound && vTexCoord.y < midRedYellowBound) {
    upperRedYellowMask = 1.0;
  }
  // Create the mask for the bottom of the Red Yellow stripes
  float lowerRedYellowMask = 0.0;
  if (vTexCoord.y > midRedYellowBound && vTexCoord.y < lowerRedYellowBound) {
    lowerRedYellowMask = 1.0;
  }
  // Replace pixels for Red/Yellow stripes
  if (
    (
      upperRedYellowMask == 1.0 &&
      abs(xForwardStripe - 0.0/nStripes) < tolerance
    ) ||
    (
      lowerRedYellowMask == 1.0 &&
      abs(xBackStripe - 1.0/nStripes) < tolerance
    )
  ) {
    color.r = 1.0;
  } else if (
    (
      upperRedYellowMask == 1.0 &&
      abs(xForwardStripe - 1.0/nStripes) < tolerance
    ) ||
    (
      lowerRedYellowMask == 1.0 &&
      abs(xBackStripe - 0.0/nStripes) < tolerance
    )
  ) {
    color.r = 1.0;
    color.g = 1.0;
  }

  // Black/Yellow stripes
  // --------------------
  float upperBlackYellowSlope = -0.0175;
  float upperBlackYellowBound = upperBlackYellowSlope*(vTexCoord.x) + 0.587;
  float midBlackYellowSlope = -0.0340;
  float midBlackYellowBound = midBlackYellowSlope*(vTexCoord.x) + 0.625;
  float lowerBlackYellowSlope = -0.045;
  float lowerBlackYellowBound = lowerBlackYellowSlope*(vTexCoord.x) + 0.655;
  // Create the mask for the top of the Black/Yellow stripes
  float upperBlackYellowMask = 0.0;
  if (vTexCoord.y > upperBlackYellowBound && vTexCoord.y < midBlackYellowBound) {
    upperBlackYellowMask = 1.0;
  }
  // Create the mask for the bottom of the Black/Yellow stripes
  float lowerBlackYellowMask = 0.0;
  if (vTexCoord.y > midBlackYellowBound && vTexCoord.y < lowerBlackYellowBound) {
    lowerBlackYellowMask = 1.0;
  }
  // Replace pixels for Black/Yellow stripes
  if (
    (
      upperBlackYellowMask == 1.0 &&
      abs(xForwardStripe - 0.0/nStripes) < tolerance
    ) ||
    (
      lowerBlackYellowMask == 1.0 &&
      abs(xBackStripe - 1.0/nStripes) < tolerance
    )
  ) {
    color.rgb = vec3(0.0);
  } else if (
    (
      upperBlackYellowMask == 1.0 &&
      abs(xForwardStripe - 1.0/nStripes) < tolerance
    ) ||
    (
      lowerBlackYellowMask == 1.0 &&
      abs(xBackStripe - 0.0/nStripes) < tolerance
    )
  ) {
    color.rg = vec2(1.0);
  }

  // // Replace pixels for Red/Yellow stripes
  // if (
  //   upperRedYellowMask == 1.0 &&
  //   abs(xBackStripe - 0.0/nStripes) < tolerance
  // ) {
  //   color.r = 1.0;
  // } else if (
  //   upperRedYellowMask == 1.0 &&
  //   abs(xBackStripe - 1.0/nStripes) < tolerance
  // ) {
  //   color.r = 1.0;
  //   color.g = 1.0;
  // }

  // Replace pixels for Black/Yellow stripes
  if (
    upperBlackYellowMask == 1.0 &&
    abs(xForwardStripe - 0.0/nStripes) < tolerance
  ) {
    color.rgb = vec3(0.0);
  } else if (
    upperBlackYellowMask == 1.0 &&
    abs(xForwardStripe - 1.0/nStripes) < tolerance
  ) {
    color.rg = vec2(1.0);
  }

  // if (
  //   upperBlackYellowMask == 1.0 &&
  //   abs(xBackStripe - 0.0/nStripes) < tolerance
  // ) {
  //   color.rgb = vec3(0.0);
  // } else if (
  //   upperBlackYellowMask == 1.0 &&
  //   abs(xBackStripe - 1.0/nStripes) < tolerance
  // ) {
  //   color.rg = vec2(1.0);
  // }

  gl_FragColor = vec4(color, 1.0);
}
