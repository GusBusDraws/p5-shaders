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
  vec2 pixelCoord = vTexCoord * vec2(uWidth, uHeight);
  // Forward stripe
  float forwardDirection;
  if (vTexCoord.x < 0.5) {
    forwardDirection = 1.0;
  } else {
    forwardDirection = -1.0;
  }
  float xForward = (
    pixelCoord.x + 0.5 * pixelCoord.y + forwardDirection*uFrame
  ) / colorWidth;
  float stripeForward = mod(floor(xForward), nStripes);

  // Red/Yellow stripes
  // ------------------
  float upperRedYellowSlope = -0.015;
  float upperRedYellowBound = upperRedYellowSlope*(vTexCoord.x) + 0.3955;
  float midRedYellowSlope = -0.016;
  float midRedYellowBound = midRedYellowSlope*(vTexCoord.x) + 0.425;
  float midRedYellowPixelY = midRedYellowBound * uHeight;
  float offsetRedYellow = midRedYellowPixelY / colorWidth;
  float lowerRedYellowSlope = -0.017;
  float lowerRedYellowBound = lowerRedYellowSlope*(vTexCoord.x) + 0.457;
  // Create the mask for the top of the Red Yellow stripes
  float forwardRedYellowMask = 0.0;
  if (
    (
      vTexCoord.x < 0.5 &&
      vTexCoord.y > upperRedYellowBound &&
      vTexCoord.y < midRedYellowBound
    ) ||
    (
      vTexCoord.x > 0.5 &&
      vTexCoord.y > midRedYellowBound &&
      vTexCoord.y < lowerRedYellowBound
    )
  ) {
    forwardRedYellowMask = 1.0;
  }
  // Create the mask for the bottom of the Red Yellow stripes
  float backRedYellowMask = 0.0;
  if (
    (
      vTexCoord.x < 0.5 &&
      vTexCoord.y > midRedYellowBound &&
      vTexCoord.y < lowerRedYellowBound
    ) ||
    (
      vTexCoord.x > 0.5 &&
      vTexCoord.y > upperRedYellowBound &&
      vTexCoord.y < midRedYellowBound
    )
  ) {
    backRedYellowMask = 1.0;
  }
  // Replace pixels for Red/Yellow stripes
  float backDirectionRY;
  if (vTexCoord.x < 0.5) {
    backDirectionRY = 1.0;
  } else {
    backDirectionRY = -1.0;
  }
  float coordBackwardRedYellow = (
    pixelCoord.x - 0.5 * pixelCoord.y
    + midRedYellowPixelY
    + backDirectionRY*uFrame
  ) / colorWidth;
  float stripeBackRedYellow = mod(floor(coordBackwardRedYellow), nStripes);
  if (forwardRedYellowMask == 1.0) {

    if (stripeForward == 0.0) {
      color.rgb = vec3(1.0, 0.0, 0.0); // Red
    } else {
      color.rgb = vec3(1.0, 1.0, 0.0); // Yellow
    }

  } else if (backRedYellowMask == 1.0) {

    if (stripeBackRedYellow == 0.0) {
      color.rgb = vec3(1.0, 0.0, 0.0); // Red
    } else {
      color.rgb = vec3(1.0, 1.0, 0.0); // Yellow
    }

  }

  // Black/Yellow stripes
  // --------------------
  float upperBlackYellowSlope = -0.0175;
  float upperBlackYellowBound = upperBlackYellowSlope*(vTexCoord.x) + 0.587;
  float midBlackYellowSlope = -0.0340;
  float midBlackYellowBound = midBlackYellowSlope*(vTexCoord.x) + 0.625;
  float midBlackYellowPixelY = midBlackYellowBound * uHeight;
  float offsetBlackYellow = midBlackYellowPixelY / colorWidth;
  float lowerBlackYellowSlope = -0.04;
  float lowerBlackYellowBound = lowerBlackYellowSlope*(vTexCoord.x) + 0.655;
  // Create the mask for the top of the Black/Yellow stripes
  float forwardBlackYellowMask = 0.0;
  float xMidBY = 0.5;
  if (
    (
      vTexCoord.x < xMidBY &&
      vTexCoord.y > upperBlackYellowBound &&
      vTexCoord.y < midBlackYellowBound
    ) ||
    (
      vTexCoord.x > xMidBY &&
      vTexCoord.y > midBlackYellowBound &&
      vTexCoord.y < lowerBlackYellowBound
    )
  ) {
    forwardBlackYellowMask = 1.0;
  }
  // Create the mask for the bottom of the Black/Yellow stripes
  float backBlackYellowMask = 0.0;
  if (
    (
      vTexCoord.x < xMidBY &&
      vTexCoord.y > midBlackYellowBound &&
      vTexCoord.y < lowerBlackYellowBound
    ) ||
    (
      vTexCoord.x > xMidBY &&
      vTexCoord.y > upperBlackYellowBound &&
      vTexCoord.y < midBlackYellowBound
    )
  ) {
    backBlackYellowMask = 1.0;
  }
  // Replace pixels for Black/Yellow stripes
  float backDirectionBY;
  if (vTexCoord.x < xMidBY) {
    backDirectionBY = 1.0;
  } else {
    backDirectionBY = -1.0;
  }
  float coordBackwardBlackYellow = (
    pixelCoord.x - 0.5 * pixelCoord.y
    + midBlackYellowPixelY
    + backDirectionBY*uFrame
  ) / colorWidth;
  float stripeBackBlackYellow = mod(floor(coordBackwardBlackYellow), nStripes);

  if (forwardBlackYellowMask == 1.0) {

    if (stripeForward == 0.0) {
      color.rgb = vec3(0.0, 0.0, 0.0); // Black
    } else {
      color.rgb = vec3(1.0, 1.0, 0.0); // Yellow
    }

  } else if (backBlackYellowMask == 1.0) {

    if (stripeBackBlackYellow == 0.0) {
      color.rgb = vec3(0.0, 0.0, 0.0); // Black
    } else {
      color.rgb = vec3(1.0, 1.0, 0.0); // Yellow
    }

  }

  gl_FragColor = vec4(color, 1.0);
}
