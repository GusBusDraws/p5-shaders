varying vec2 vTexCoord;
uniform vec2 uResolution;
uniform float uTime;
uniform float uFrame;
uniform float uCellSize;
uniform vec2 uCellShift;
uniform float uSeed;
uniform float uSeedDensity;
uniform float uEvolutionDensity;
uniform sampler2D uPreviousFrame;


float randomCell(
  vec2 uv,
  vec2 resolution,
  float cellSize,
  float seed,
  float density
) {
  // Convert pixel coordinates into cell coordinates
  vec2 coord = uv * resolution;
  vec2 cell = floor(coord / cellSize);

  // Seed randomness with time and a random value
  float sample = random(cell + seed);

  // Determine whether the cell should be black or white
  return step(1.0 - density, sample);
}


float getNeighboringCell(int x, int y) {
  vec2 cellOffset = vec2(float(x), float(y));
  // Calculate the grid dimensions
  vec2 gridSize = floor(uResolution / uCellSize);

  // Find the current cell and its neighboring cell
  vec2 cell = floor(vTexCoord * uResolution / uCellSize) + uCellShift;
  vec2 neighborCell = cell + cellOffset;

  // Wrap cell coordinates around the grid
  neighborCell = mod(
    mod(neighborCell, gridSize) + gridSize,
    gridSize
  );

  // Sample the center of the neighboring cell
  vec2 sampleCoord =
    (neighborCell + 0.5) * uCellSize / uResolution;

  return texture2D(uPreviousFrame, sampleCoord).r;
}


float applyGameOfLife(float nLivingNeighbors) {
  float cell = getNeighboringCell(0, 0);
  bool isLiving = cell > 0.5;

  // Rules for Conway's Game of Life
  if (isLiving && nLivingNeighbors < 2.0) {
    // UNDERPOPULATION
    // Living cells with fewer than two living neighbors die
    return 0.0;
  } else if (isLiving && (nLivingNeighbors == 2.0 || nLivingNeighbors == 3.0)) {
    // SURVIVAL
    // Living cells with two or three living neighbors live on to the next generation
    return 1.0;
  } else if (isLiving && nLivingNeighbors > 3.0) {
    // OVERPOPULATION
    // Living cells with more than three living neighbors die
    return 0.0;
  } else if (!isLiving && nLivingNeighbors == 3.0) {
    // REPRODUCTION
    // Dead cells with exactly three living neighbors becomes a living cell
    return 1.0;
  }
  return 0.0;
}


void main() {
  float cell;
  float nLivingNeighbors = (
    getNeighboringCell(-1, -1) +
    getNeighboringCell(-1,  0) +
    getNeighboringCell(-1,  1) +
    getNeighboringCell( 0, -1) +
    getNeighboringCell( 0,  1) +
    getNeighboringCell( 1, -1) +
    getNeighboringCell( 1,  0) +
    getNeighboringCell( 1,  1)
  );
  if (float(uFrame) == 1.0) {
    // Generate a random value per pixel for the first frame
    cell = randomCell(
      vTexCoord, uResolution, uCellSize, uSeed, uSeedDensity
    );
  } else {
    cell = float(applyGameOfLife(nLivingNeighbors));
    float randomChange = randomCell(
      vTexCoord, uResolution, uCellSize, uSeed, uEvolutionDensity
    );
    if (nLivingNeighbors >= 1.0 && randomChange == 1.0) {
      cell = 1.0;
    }
  }

  gl_FragColor = vec4(vec3(cell), 1.0);
}
