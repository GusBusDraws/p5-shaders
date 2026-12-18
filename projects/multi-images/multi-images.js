let img1;
let img2;
let img3;
let alphaFilter;

async function setup() {
  createCanvas(800, 600, WEBGL);
  [img1, img2, img3] = await Promise.all([
    loadImage('./images/foggy-forest.jpg'),
    loadImage('./images/art-cables.jpg'),
    loadImage('./images/overrun-hotspot.jpg'),
  ]);

  // Load shader files as arrays of lines
  let utilsLines = await loadStrings("./shaders/utils.glsl");
  let mainLines = await loadStrings("./shaders/multi-images.glsl");
  alphaFilter = createFilterShader(
    utilsLines.join("\n") + "\n" + mainLines.join("\n"),
  );
  // alphaFilter = await loadFilterShader("./shaders/multi-images.glsl");

  alphaFilter.setUniform('uImg1', img1);
  alphaFilter.setUniform('uImg2', img2);
  alphaFilter.setUniform('uImg3', img3);

  // Pass aspect ratios so images don't stretch
  alphaFilter.setUniform('uCanvasAspect', width / height);
  alphaFilter.setUniform('uAspect1', img1.width / img1.height);
  alphaFilter.setUniform('uAspect2', img2.width / img2.height);
  alphaFilter.setUniform('uAspect3', img3.width / img3.height);
}

function draw() {
  clear();
  background(100);
  filter(alphaFilter);
}

function keyPressed() {
  if (key === 's') {
    save("multi-Image.png")
  }
}
