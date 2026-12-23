varying vec2 vTexCoord;
uniform float uFrame;
uniform float uWidth;
uniform float uHeight;

void main() {

  float nColors = 3.0;
  float colorWidth = 10.0;
  float coord = floor((vTexCoord.x + 0.1*vTexCoord.y)*uWidth/colorWidth - uFrame*nColors/colorWidth) / nColors;
  float x = mod(coord, 1.0);

  vec3 color = vec3(0.0);
  float tolerance = 0.0001;
  if (abs(x - 0.0/nColors) < tolerance) {
    color.r = 1.0;
  } else if (abs(x - 1.0/nColors) < tolerance) {
    color.r = 1.0;
    color.g = 1.0;
  }
  // else if (abs(x - 2.0/nColors) < tolerance) {
  //   color.r = 1.0;
  //   color.g = 1.0;
  //   color.b = 1.0;
  // }

  gl_FragColor = vec4(color, 1.0);
}
