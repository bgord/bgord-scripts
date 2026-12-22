import { readdir } from "node:fs/promises";

const MODULES_DIR = "modules";
const IMPORT = /from "\+([a-z-]+)[/"]/g;

const entries = await readdir(MODULES_DIR, { withFileTypes: true });
const contexts = entries
  .filter((entry) => entry.isDirectory())
  .map((entry) => entry.name)
  .sort();

const dependencies: { from: string; to: string }[] = [];

for (const from of contexts) {
  for (const file of new Bun.Glob("**/*.ts").scanSync(`${MODULES_DIR}/${from}`)) {
    const source = await Bun.file(`${MODULES_DIR}/${from}/${file}`).text();

    for (const [, to] of source.matchAll(IMPORT)) {
      if (!to || to === from || !contexts.includes(to)) continue;

      dependencies.push({ from, to });
    }
  }
}

const isolated = contexts.filter(
  (context) => !dependencies.some(({ from, to }) => from === context || to === context),
);
const edges = new Set(dependencies.map(({ from, to }) => `  ${from} --> ${to}`));

console.log(
  [
    "```mermaid",
    "graph LR",
    ...isolated.map((context) => `  ${context}`),
    ...Array.from(edges).sort(),
    "```",
  ].join("\n"),
);
