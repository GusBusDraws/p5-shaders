varying vec2 vTexCoord;
uniform sampler2D tex0;

uniform sampler2D uImg1;
uniform sampler2D uImg2;
uniform sampler2D uImg3;

// Aspect ratios (width / height)
uniform float uCanvasAspect;
uniform float uAspect1;
uniform float uAspect2;
uniform float uAspect3;

void main() {
  vec4 c1 = sampleImage(
    uImg1, vTexCoord, uAspect1, uCanvasAspect,
    0, vec2(0.0, 0.0)
  );

  vec4 c2 = sampleImage(
    uImg2, vTexCoord, uAspect2, uCanvasAspect,
    2, vec2(0.0, 0.0)
  );

  vec4 c3 = sampleImage(
    uImg3, vTexCoord, uAspect3, uCanvasAspect,
    1, vec2(-0.4, 0.0)
  );

  vec4 outColor = vec4(1.0);
  // outColor.a = 1.0;

  // outColor = c1;
  // if (c2.r > 0.5 && c2.b < 0.6) {
  //   outColor.rg = c2.rg;
  // } else if (c3.r > 0.5) {
  //   outColor = c3;
  // }

  // Cool color palette
  vec3 c3Hsv = rgbToHsv(c3.rgb);

  vec3 c2Hsv = rgbToHsv(c2.rgb);
  outColor.rgb = c2Hsv.yyy;

  gl_FragColor = vec4(outColor.rgb * outColor.a, outColor.a);
}
