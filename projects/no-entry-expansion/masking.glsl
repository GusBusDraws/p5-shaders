varying vec2 vTexCoord;
uniform float uFrame;
uniform vec2 uResolution;
uniform sampler2D uTextureGol;
uniform sampler2D uTexturePhoto;
uniform float uLowerLuminance;
uniform float uUpperLuminance;
uniform float uLowerRed;
uniform float uUpperRed;
uniform float uLowerGreen;
uniform float uUpperGreen;
uniform float uLowerBlue;
uniform float uUpperBlue;
uniform float uLowerHue;
uniform float uUpperHue;
uniform float uLowerSaturation;
uniform float uUpperSaturation;
uniform float uLowerValue;
uniform float uUpperValue;


void main() {

  vec4 texelPhoto = texture2D(uTexturePhoto, vTexCoord);
  float levels = 2.0;
  texelPhoto.rgb = floor(texelPhoto.rgb * levels) / (levels - 1.0);
  texelPhoto.rgb = clamp(texelPhoto.rgb, 0.0, 1.0);

  float lum = dot(texelPhoto.rgb, vec3(0.2126, 0.7152, 0.0722));
  float maskLum = (
    lum >= uLowerLuminance && lum <= uUpperLuminance
  ) ? 1.0 : 0.0;

  float maskRed = (
    texelPhoto.r >= uLowerRed && texelPhoto.r <= uUpperRed
  ) ? 1.0 : 0.0;
  float maskGreen = (
    texelPhoto.g >= uLowerGreen && texelPhoto.g <= uUpperGreen
  ) ? 1.0 : 0.0;
  float maskBlue = (
    texelPhoto.b >= uLowerBlue && texelPhoto.b <= uUpperBlue
  ) ? 1.0 : 0.0;

  vec3 hsv = rgbToHsv(texelPhoto.rgb);
  float maskHue = (
    hsv.x >= uLowerHue && hsv.x <= uUpperHue
  ) ? 1.0 : 0.0;
  float maskSaturation = (
    hsv.y >= uLowerSaturation && hsv.y <= uUpperSaturation
  ) ? 1.0 : 0.0;
  float maskValue = (
    hsv.z >= uLowerValue && hsv.z <= uUpperValue
  ) ? 1.0 : 0.0;

  float alpha = (
    maskLum * maskRed * maskGreen * maskBlue *
    maskHue * maskSaturation * maskValue
  );

  if (vTexCoord.x > 0.35 && vTexCoord.x < 0.7) {
    alpha = 1.0;
  }

  gl_FragColor = vec4(texelPhoto.rgb, alpha);
  // gl_FragColor = vec4(texelPhoto.rgb, 0.5);
}
