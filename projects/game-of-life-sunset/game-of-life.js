let golShader;
let edgesShader;
let lastState;
let nextState;
let startTime;
let w = 800;
let h = 600;
// Game of Life parameters
let generationInterval = 100; // milliseconds
let lastGenerationTime = 0;
let pulseInterval = 10*generationInterval; // milliseconds
let lastPulseTime = 0;
let generation = 0;
let cellSize = 1.75;
let cellShift = [-1.0, 1.0];
let seed;
let seedDensity = 0.15;
let evolutionDensity = 0.00; // Keep a balanced amount of living cells
let gridWidth = w / cellSize;
let gridHeight = h / cellSize;
let nColors = 5;
let palette;
// Animation
let saveAnimation = false;
let animationName = "gol-sunset-wip-5-evolution.gif";
let nSeconds = 10;

function resetSketch() {
  frameCount = 1;

  // Reset generation tracking
  generation = 0;
  lastGenerationTime = 0;
  lastPulseTime = 0;

  // Clear both Game of Life framebuffers
  lastState.begin();
  clear();
  lastState.end();

  nextState.begin();
  clear();
  nextState.end();
}

async function setup() {
  createCanvas(w, h, WEBGL);
  pixelDensity(1);
  frameRate(30);

  // Create framebuffers
  lastState = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  nextState = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  recolored = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });

  // Load images
  imgSunset = await loadImage("./images/cr-sunset.jpg");
  palette = extractDominantColors(
    imgSunset, nColors, true
  );

  // Load shader files as arrays of lines
  let vertLines = await loadStrings("./shaders/vertex.glsl");
  let utilsLines = await loadStrings("./shaders/utils.glsl");
  let golLines = await loadStrings("./projects/game-of-life-sunset/game-of-life.glsl");
  let recolorLines = await loadStrings("./projects/game-of-life-sunset/recolor-gol.glsl");
  let edgesLines = await loadStrings("./projects/game-of-life-sunset/edges-to-gol.glsl");
  let fragHeader = `
precision highp float;
#define MAX_COLORS ${nColors}
  `;
  golShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + golLines.join("\n"),
  );
  edgesShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + edgesLines.join("\n"),
  );
  // saveStrings(
  //   [fragHeader + "\n" + utilsLines.join("\n") + "\n" + edgesLines.join("\n")],
  //   'temp.txt',
  // );
  recolorShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + recolorLines.join("\n"),
  );

  resetSketch();

  if (saveAnimation) {
    saveGif(animationName, nSeconds);
  }
}

function draw() {
  let currentTime = millis();
  // Only calculate a new generation when the interval has elapsed
  if (
    generation === 0 ||
    currentTime - lastGenerationTime >= generationInterval
  ) {
    nextState.begin();
    clear();
    shader(golShader);
    golShader.setUniform("uFrame", frameCount);
    golShader.setUniform('uResolution', [gridWidth, gridHeight]);
    golShader.setUniform('uTime', currentTime);
    golShader.setUniform('uCellSize', cellSize);
    golShader.setUniform("uCellShift", cellShift);
    golShader.setUniform('uSeed', random(1));
    golShader.setUniform('uSeedDensity', seedDensity);
    golShader.setUniform('uEvolutionDensity', evolutionDensity);
    golShader.setUniform('uPreviousFrame', lastState);
    noStroke();
    rect(-width/2, -height/2, width, height);
    resetShader();
    nextState.end();

    // Swap framebuffers
    let temp = lastState;
    lastState = nextState;
    nextState = temp;

    generation++;
    lastGenerationTime = currentTime;
  }

  if (
    generation > 0 &&
    currentTime - lastPulseTime >= pulseInterval
  ) {
    nextState.begin();
    clear();
    shader(edgesShader);
    edgesShader.setUniform("uFrame", frameCount);
    edgesShader.setUniform('uTime', currentTime);
    edgesShader.setUniform('uResolution', [gridWidth, gridHeight]);
    edgesShader.setUniform('uCellSize', cellSize);
    edgesShader.setUniform("uTextureSunset", imgSunset);
    edgesShader.setUniform('uPreviousFrame', lastState);
    noStroke();
    rect(-width/2, -height/2, width, height);
    resetShader();
    nextState.end();

    // Swap framebuffers
    let temp = lastState;
    lastState = nextState;
    nextState = temp;

    lastPulseTime = currentTime;
  }

  recolored.begin()
  shader(recolorShader);
  recolorShader.setUniform("uFrame", frameCount);
  recolorShader.setUniform("uResolution", [width, height]);
  recolorShader.setUniform("uPalette", palette.flat());
  recolorShader.setUniform("uTextureGol", lastState);
  recolorShader.setUniform("uTextureSunset", imgSunset);
  noStroke();
  rect(-width/2, -height/2, width, height);
  resetShader();
  recolored.end()

  image(recolored, -width/2, -height/2, width, height);
  // image(nextState, -width/2, -height/2, width, height);
}
