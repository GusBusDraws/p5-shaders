# p5-shaders

A collection of GLSL shaders written to be executed from p5.js sketches.

## Projects

## game-of-life-sunset

A three step shader pipeline:
1. Game of Life pass: Read the last state, calculate the next generation, and write to the next state.
2. Sobel edge filter pass: Read the resulting state after the Game of Life pass, adds binary edges calculated from sunset image, and writes the combined result to the next state.
3. Recolor pass: Reads the final state and displays it.
