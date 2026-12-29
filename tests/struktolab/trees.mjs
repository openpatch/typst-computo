// Translates the pseudocode examples with StruktoLab's own parser into its JSON
// trees (trees.json). tests/structogram-parser.typ checks that computo reads
// the pseudocode and the trees into the same structure.
// Usage: node tests/struktolab/trees.mjs <path to struktolab/packages/struktolab>
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";
const lib = process.argv[2];
const { parsePseudocode, KEYWORDS_DE, KEYWORDS_EN } = await import(join(lib, "src/common/pseudocode-parser.js"));
const here = new URL(".", import.meta.url).pathname;
const examples = JSON.parse(readFileSync(join(here, "beispiele.json"), "utf8"));
const strip = (node) => JSON.parse(JSON.stringify(node, (k, v) => (k === "id" ? undefined : v)));
const out = {
  de: examples.de.map((s) => strip(parsePseudocode(s, KEYWORDS_DE))),
  en: examples.en.map((s) => strip(parsePseudocode(s, KEYWORDS_EN))),
};
writeFileSync(join(here, "trees.json"), JSON.stringify(out, null, 1));
console.log("trees.json written");
