varying vec2 vTexCoord;
uniform float uFrame;
uniform float uTime;
uniform vec2 uResolution;
uniform float uCellSize;
uniform float uSeed;
uniform float uEdgeDensity;
uniform sampler2D uTextureSunset;
uniform sampler2D uPreviousFrame;


void main() {

  // Find center of current Game of Life cell
  vec2 cellCoord = floor(vTexCoord * uResolution);
  vec2 cellCenter = (cellCoord + 0.5) / uResolution;

  float previousState = texture2D(
    uPreviousFrame, cellCenter
  ).r;
  vec4 texelSunset = texture2D(uTextureSunset, cellCenter);

  // Calculate distance between neighboring cell centers
  vec2 texelSize = uCellSize / uResolution;
  float edge = sobel(
    uTextureSunset, cellCenter, texelSize, 0.9
  );

  // Subtract cells randomly from edges
  float keepEdge = randomCell(
    cellCoord, uSeed, uEdgeDensity
  );

  edge *= keepEdge;

  // Overwrite previous state with edges
  float nextState = max(previousState, edge);
  gl_FragColor = vec4(vec3(nextState), 1.0);
}
