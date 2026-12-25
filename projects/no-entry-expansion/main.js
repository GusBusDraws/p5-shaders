let gcaShader;
let edgesShader;
let maskingShader;
let lastState;
let nextState;
let masked;
let startTime;
let w = 800;
let h = 600;
// Masking shader
let viewSliders = false;
let names = [
  "uLowerLuminance",  "uUpperLuminance",
  "uLowerRed",        "uUpperRed",
  "uLowerGreen",      "uUpperGreen",
  "uLowerBlue",       "uUpperBlue",
  "uLowerHue",        "uUpperHue",
  "uLowerSaturation", "uUpperSaturation",
  "uLowerValue",      "uUpperValue",
];
// Animation
let saveAnimation = false;
let animationName = "no-entry-wip-5-stripes-aligned.gif";
let nSeconds = 6;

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
  let canvas = createCanvas(w, h, WEBGL);
  canvas.parent("canvas")
  pixelDensity(1);
  frameRate(10);

  // Create framebuffers
  lastState = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  nextState = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  masked = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });
  pattern = createFramebuffer({
    textureFiltering: NEAREST,
    depth: false,
  });

  // Load images
  img = await loadImage("./images/cork-no-entry.jpg");

  // Load shader files as arrays of lines
  let vertLines = await loadStrings("./shaders/vertex.glsl");
  let utilsLines = await loadStrings("./shaders/utils.glsl");
  let project = "no-entry-expansion"
  let caLines = await loadStrings("./projects/"+project+"/ca.glsl");
  let maskingLines = await loadStrings("./projects/"+project+"/masking.glsl");
  let patternLines = await loadStrings("./projects/"+project+"/pattern.glsl");
  let fragHeader = `
precision highp float;
  `;
  caShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + caLines.join("\n"),
  );
  maskingShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + maskingLines.join("\n"),
  );
  patternShader = createShader(
    vertLines.join("\n"),
    fragHeader + "\n" + utilsLines.join("\n") + "\n" + patternLines.join("\n"),
  );

  resetSketch();

  // Create sliders and place them beside the canvas
  sliders = {}
  for (let i=0; i<names.length; i++){
    let name = names[i];
    sliders[name] = {};
    sliders[name]["value"] = name.includes("Lower")? 0 : 255;
    sliders[name]["labelStr"] = name + ": " + sliders[name]["value"];
    sliders[name]["label"] = createP(sliders[name]["labelStr"]);
    sliders[name]["label"].parent("sliders")
    sliders[name]["slider"] = createSlider(0, 255, sliders[name]["value"]);
    sliders[name]["slider"].parent("sliders")
    // Call udpateValues() when the slider changes
    sliders[name]["slider"].input(updateValues);
  }
  let name = "uLowerLuminance"
  sliders[name]["value"] = 16;
  sliders[name]["labelStr"] = name + ": " + sliders[name]["value"];
  sliders[name]["label"].html(sliders[name]["labelStr"]);

  if (saveAnimation) {
    saveGif(animationName, nSeconds);
  }
}

function draw() {
  pattern.begin()
  clear();
  shader(patternShader);
  patternShader.setUniform("uFrame", frameCount);
  patternShader.setUniform("uWidth", w);
  patternShader.setUniform("uHeight", h);
  patternShader.setUniform("uTexturePhoto", img);
  noStroke();
  rect(-width/2, -height/2, width, height);
  resetShader();
  pattern.end()
  image(pattern, -width/2, -height/2, width, height);

  masked.begin()
  clear();
  shader(maskingShader);
  maskingShader.setUniform("uTexturePhoto", img);
  for (let name of names) {
    maskingShader.setUniform(name, float(sliders[name]["value"] / 255.0));
  }
  noStroke();
  rect(-width/2, -height/2, width, height);
  resetShader();
  masked.end()
  image(masked, -width/2, -height/2, width, height);
}

function updateValues() {
  for (let i=0; i<names.length; i++){
    let name = names[i];
    sliders[name]["value"] = sliders[name]["slider"].value();
    sliders[name]["labelStr"] = name + ": " + sliders[name]["value"];
    sliders[name]["label"].html(sliders[name]["labelStr"]);
  }
}
