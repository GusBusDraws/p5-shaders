let golShader;
let lastState;
let nextState;
let startTime;
let w = 800;
let h = 600;
// Update parameters
let updateInterval = 50; // milliseconds
let lastupdateTime = 0;
let update = 0;
let cellSize = 1.75;
let seed;
let seedDensity = 0.15;
let gridWidth = w / cellSize;
let gridHeight = h / cellSize;
let nColors = 5;
let palette;
// Animation
let saveAnimation = false;
let animationName = "sinusoidal-sunset-wip-2.gif";
let nSeconds = 10;

function resetSketch() {
  frameCount = 1;
  seed = random(1);

  // Reset generation tracking
  generation = 0;
  lastGenerationTime = 0;

  // Clear framebuffer
  nextFrame.begin();
  clear();
  nextFrame.end();
}

async function setup() {
  createCanvas(w, h, WEBGL);
  pixelDensity(1);
  frameRate(30);

  // Create framebuffers
  lastFrame = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  nextFrame = createFramebuffer({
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
  let mainLines = await loadStrings("./projects/sinusoidal-sunset/sinusoidal-sunset.glsl");
  let fragHeader = `
precision highp float;
#define MAX_COLORS ${nColors}
  `;
  mainShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + mainLines.join("\n"),
  );

  resetSketch();

  if (saveAnimation) {
    saveGif(animationName, nSeconds);
  }
}

function draw() {
  let currentTime = millis();
  if (
    update === 0 ||
    currentTime - lastUpdateTime >= updateInterval
  ) {
    nextFrame.begin()
    shader(mainShader);
    mainShader.setUniform("uFrame", frameCount);
    mainShader.setUniform("uTime", frameCount);
    mainShader.setUniform('uResolution', [gridWidth, gridHeight]);
    mainShader.setUniform('uCellSize', cellSize);
    mainShader.setUniform('uSeed', seed);
    mainShader.setUniform('uDensity', seedDensity);
    mainShader.setUniform("uPalette", palette.flat());
    mainShader.setUniform("uTextureSunset", imgSunset);
    noStroke();
    rect(-width/2, -height/2, width, height);
    resetShader();
    nextFrame.end()
    // let temp = lastState;
    // lastState = nextState;
    // nextState = temp;

    update++;
    lastUpdateTime = currentTime;
  }
  image(nextFrame, -width/2, -height/2, width, height);
}


function keyPressed() {
  if (key === 's') {
    save("game-of-life.png")
  } else if (key === 'r') {
    resetSketch();
  }
}
