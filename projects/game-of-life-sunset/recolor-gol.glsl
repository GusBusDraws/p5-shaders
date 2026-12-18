varying vec2 vTexCoord;
uniform float uFrame;
uniform vec2 uResolution;
uniform vec3 uPalette[MAX_COLORS];
uniform sampler2D uTextureGol;
uniform sampler2D uTextureSunset;


void main() {

  vec4 texGol = texture2D(uTextureGol, vTexCoord);
  vec4 texSunset = texture2D(uTextureSunset, vTexCoord);
  vec4 outColor = vec4(1.0);

  float offset = mod(uFrame, uResolution.x) / uResolution.x;
  float x = fract(vTexCoord.x - offset);

  if (
    texSunset.r < 100.0 / 255.0 &&
    texSunset.g < 100.0 / 255.0 &&
    texSunset.b < 100.0 / 255.0
  ) {
    outColor.rgb = texSunset.rgb;
  } else {
    if (texGol.r == 0.0) {
      outColor.rgb = vec3(uPalette[1]);
    } else {
      outColor.rgb = vec3(uPalette[4]);
    }
    // for (int i = 0; i < MAX_COLORS; i++) {
    //   float start = float(i) / float(MAX_COLORS);
    //   float end = float(i + 1) / float(MAX_COLORS);

    //   if (x >= start && x < end) {
    //     outColor.rgb = uPalette[i];
    //   }
    // }
  }

  gl_FragColor = outColor;
  // gl_FragColor = texSunset;
}
