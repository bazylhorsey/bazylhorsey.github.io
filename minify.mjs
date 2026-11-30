// Minify the scripts `jorn build` wrote to build/, in place.
//
//   node jorn/cli/jorn.mjs build && node minify.mjs
//
// `jorn build` compiles with `elm make --optimize`, which doesn't minify.
// This runs terser over each page's program with the settings the Elm guide
// recommends (elm-lang.org/0.19.1/optimize), and over jorn.js as a module,
// which roughly halves what a visitor downloads. The `?v=` hashes in the
// pages were taken before this, from the unminified files, and still change
// whenever a script does, since minifying the same file gives the same result.
//
// Needs terser: npm install --no-save terser

import { readFile, readdir, writeFile } from "node:fs/promises";
import { minify } from "terser";

const build = new URL("./build/", import.meta.url);

// Elm's own functions have no side effects, so terser can drop unused calls.
const elm = {
  compress: {
    pure_funcs: ["F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "A2", "A3", "A4", "A5", "A6", "A7", "A8", "A9"],
    pure_getters: true,
    keep_fargs: false,
    unsafe_comps: true,
    unsafe: true,
    passes: 2,
  },
  mangle: true,
};

const jorn = { module: true, compress: { passes: 2 }, mangle: true };

let before = 0;
let after = 0;
for (const name of await readdir(build)) {
  if (!name.endsWith(".js")) continue;
  const file = new URL(name, build);
  const source = await readFile(file, "utf8");
  const { code } = await minify(source, name === "jorn.js" ? jorn : elm);
  await writeFile(file, code);
  before += source.length;
  after += code.length;
  console.log(`${name}: ${source.length} -> ${code.length} bytes`);
}
console.log(`scripts: ${before} -> ${after} bytes`);
