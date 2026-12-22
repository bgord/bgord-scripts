import { readdir } from "node:fs/promises";
import { SourceMap } from "node:module";

const RAW_DIR = "reports/e2e-coverage-raw";
const THRESHOLD = 99.5;
const IGNORE_NEXT = /\/\*\s*v8 ignore next(?:\s+(\d+))?\s*\*\//;

type V8Range = { startOffset: number; endOffset: number; count: number };
type V8Entry = { url: string; functions: { ranges: V8Range[] }[] };

const bundles = new Map<string, { code: string; executed: Uint8Array }>();

for (const file of await readdir(RAW_DIR)) {
  const entries: V8Entry[] = await Bun.file(`${RAW_DIR}/${file}`).json();

  for (const entry of entries) {
    const pathname = URL.parse(entry.url)?.pathname ?? "";
    if (!/^\/public\/.+\.js$/.test(pathname)) continue;

    const path = pathname.slice(1);
    if (!bundles.has(path)) {
      const code = await Bun.file(path).text();
      bundles.set(path, { code, executed: new Uint8Array(code.length) });
    }
    const bundle = bundles.get(path)!;

    // Nested ranges come after the enclosing ones, so they overwrite their counts
    const counts = new Int32Array(bundle.code.length);
    const ranges = entry.functions
      .flatMap((fn) => fn.ranges)
      .sort((a, b) => a.startOffset - b.startOffset || b.endOffset - a.endOffset);
    for (const range of ranges) counts.fill(range.count, range.startOffset, range.endOffset);
    for (let offset = 0; offset < counts.length; offset++) if (counts[offset]! > 0) bundle.executed[offset] = 1;
  }
}

function ignoredLines(content: string): Set<number> {
  const ignored = new Set<number>();

  for (const [line, text] of content.split("\n").entries()) {
    const match = IGNORE_NEXT.exec(text);
    if (!match) continue;
    for (let next = 1; next <= Number(match[1] ?? 1); next++) ignored.add(line + next);
  }
  return ignored;
}

const lines = new Map<string, boolean>();

for (const [path, bundle] of bundles) {
  const map = new SourceMap(await Bun.file(`${path}.map`).json());
  const { sources, sourcesContent } = map.payload;
  const ignored = new Map(sources.map((source, index) => [source, ignoredLines(sourcesContent[index] ?? "")]));

  let lineStart = 0;

  for (const [line, text] of bundle.code.split("\n").entries()) {
    for (let column = 0; column <= text.length; column++) {
      const mapping = map.findEntry(line, column);

      // findEntry falls back to the closest preceding mapping, only the exact ones count
      if (!("originalSource" in mapping) || !mapping.originalSource) continue;
      if (mapping.generatedLine !== line || mapping.generatedColumn !== column) continue;

      const { originalSource, originalLine } = mapping;
      if (originalSource.includes("node_modules")) continue;
      if (ignored.get(originalSource)?.has(originalLine)) continue;

      const key = `${originalSource.replace(/^(\.\.\/)+/, "")}:${originalLine + 1}`;
      const executed = bundle.executed[lineStart + column] === 1;
      lines.set(key, (lines.get(key) ?? false) || executed);
    }
    lineStart += text.length + 1;
  }
}

if (lines.size === 0) {
  console.error("No E2E coverage collected");
  process.exit(1);
}

const uncovered = [...lines].filter(([, executed]) => !executed).map(([key]) => key);
const pct = Math.floor(((lines.size - uncovered.length) / lines.size) * 10000) / 100;

for (const key of uncovered.sort()) console.log(`uncovered ${key}`);
console.log(`E2E line coverage: ${pct}% (${lines.size - uncovered.length}/${lines.size})`);

if (pct < THRESHOLD) {
  console.error(`E2E line coverage ${pct}% is below ${THRESHOLD}%`);
  process.exit(1);
}
