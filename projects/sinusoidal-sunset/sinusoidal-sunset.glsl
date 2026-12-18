varying vec2 vTexCoord;
uniform float uFrame;
uniform float uTime;
uniform vec2 uResolution;
uniform float uCellSize;
uniform float uSeed;
uniform float uDensity;
uniform vec3 uPalette[MAX_COLORS];
uniform sampler2D uTextureSunset;


float sinCell(vec2 uv) {
  // Convert pixel coordinates into cell coordinates
  vec2 coord = uv * uResolution;
  vec2 cell = floor(coord / uCellSize);

  vec2 offset = uSeed*cell + uTime;
  float seed = fract(
    sin(dot(offset, vec2(10.0, 10.0)))
    * 50.0
  );

  // Determine whether the cell should be black or white
  return step(1.0 - uDensity, seed);
}


void main() {

  vec4 texSunset = texture2D(uTextureSunset, vTexCoord);
  vec4 outColor = vec4(1.0);

  float offset = mod(uFrame, uResolution.x) / uResolution.x;

  if (
    texSunset.r < 100.0 / 255.0 &&
    texSunset.g < 100.0 / 255.0 &&
    texSunset.b < 100.0 / 255.0
  ) {
    outColor.rgb = texSunset.rgb;
  } else {
    float cell = sinCell(vTexCoord);
    if (cell == 0.0) {
      outColor.rgb = vec3(uPalette[1]);
    } else {
      outColor.rgb = vec3(uPalette[4]);
    }
  }

  gl_FragColor = outColor;
}
