# Changes

## 2026-12-24
- Move sliders to the right side of the canvas
- Restrict `no-entry-expansion` stripes to bands on either side of the sign's stripes
- Rearrange `no-entry-expansion/pattern.glsl` and add WIP backward facing stripes to the bands
- Align forward and backward stripes in `no-entry-expansion/pattern.glsl` with an offset
- Change direction of stripes on either side of sign in `no-entry-expansion/pattern.glsl`

## 2026-12-23
- Add `hsvToRgb()` to `shaders/utils.glsl`
- Add `posterize()` to `shaders/utils.glsl`
- Replace `no-entry-expansion` stripes with HSV pixel values

## 2026-12-22
- Add `no-entry-expansion` project
- Add `masking.glsl` that takes mask values from HTML sliders
- Add `pattern.glsl` for creating scrolling stripes
- Add key press listener to `utils.js`

## 2026-12-19
- Replace time intervals with frame intervals for more consistent exporting

## 2026-12-18
- Add Sobel edge filter shader `edges-to-gol.glsl` to `game-of-life-sunset` project
- Add configurable cell shift to Game of Life shader
- Parameterize `randomCell()` and move to `utils.js`
- Incorporate pulse from image as Game of Life seed in Sobel shader
