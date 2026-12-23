
function extractDominantColors(
  img,
  nColors=8,
  returnRgbFloats=true,
) {
  img.loadPixels();

  let bits = 4
  let shift = 8 - bits;
  let histogram = new Map();

  for (let i = 0; i < img.pixels.length; i += 4) {
    let r = img.pixels[i];
    let g = img.pixels[i + 1];
    let b = img.pixels[i + 2];
    let a = img.pixels[i + 3];

    // Ignore transparent pixels
    if (a === 0) continue;

    // Quantize RGB values
    let qr = r >> shift;
    let qg = g >> shift;
    let qb = b >> shift;

    let key = (qr << (bits * 2)) | (qg << bits) | qb;

    if (!histogram.has(key)) {
      histogram.set(key, {
        r: 0,
        g: 0,
        b: 0,
        count: 0
      });
    }

    let entry = histogram.get(key);

    entry.r += r;
    entry.g += g;
    entry.b += b;
    entry.count++;
  }

  // Calculate average color for each bin
  let colors = Array.from(
    histogram.values()).map(color => ({
      r: Math.round(color.r / color.count),
      g: Math.round(color.g / color.count),
      b: Math.round(color.b / color.count),
      count: color.count
    })
  );

  // Sort by frequency and return the N most common
  let colorsSorted = (
    colors
    .sort((a, b) => b.count - a.count)
    .slice(0, nColors)
  );

  if (!returnRgbFloats) {
    return colorsSorted;
  }

  let rgbFloats = [];
  for (let colorObj of colorsSorted){
    rgbFloats.push(
      [round(colorObj.r/255, 3), round(colorObj.g/255, 3), round(colorObj.b/255, 3)].flat()
    );
  }
  return rgbFloats;
}

function keyPressed() {
  // Set spacebar to toggle play/pause of drawing loop
  if (key === ' ') {
    if (isLooping()) {
      noLoop();
      console.log('STOPPED. Press SPACE to resume.')
    } else {
      loop();
      console.log('RESUMED. Press SPACE to stop.')
    }
  }
  if (key === 's') {
    save("sketch.png");
    console.log('Frame saved as image.')
  }
  if (key === 'r') {
    resetSketch();
  }
}
