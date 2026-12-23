varying vec2 vTexCoord;
uniform float uFrame;
uniform float uWidth;
uniform float uHeight;
uniform sampler2D uTexturePhoto;

void main() {

  float nStripes = 5.0;
  float colorWidth = 20.0;
  float coord = floor(
    (vTexCoord.x + 0.5*vTexCoord.y)*uWidth/colorWidth -
    uFrame*nStripes/colorWidth
  ) / nStripes;
  float x = mod(coord, 1.0);

  vec4 texelPhoto = texture2D(uTexturePhoto, vTexCoord);
  vec3 hsv = rgbToHsv(texelPhoto.rgb);
  vec3 hue = vec3(hsv.x, 1.0, 1.0);
  vec3 hueRgb = hsvToRgb(hue);
  vec3 val = vec3(1.0, 1.0, hsv.z);
  vec3 valRgb = hsvToRgb(val);

  vec3 color = vec3(0.0);
  float tolerance = 0.0001;
  if (abs(x - 0.0/nStripes) < tolerance) {
    color.r = 1.0;
  } else if (abs(x - 1.0/nStripes) < tolerance) {
    color.r = 1.0;
    color.g = 1.0;
  } else {
    // color.rgb = hueRgb.rgb;
    color.rgb = hsv.xyz;
    // color.rgb = posterize(texelPhoto.rgb, 2.0);
    // color.rgb = vec3(1.0, 1.0, hsv.x);
  }

  if (hsv.z < 0.25) {
    color.rgb = valRgb.rgb;
  }

  gl_FragColor = vec4(color, 1.0);
}
