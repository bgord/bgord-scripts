import path from "node:path";
import { API, formatDiagnostics } from "typescript/async";

await using api = new API();
const snapshot = await api.createSnapshot({ openProjects: [path.resolve("tsconfig.json")] });

const suggestions = await Promise.all(
  snapshot.getProjects().map((project) => project.program.getSuggestionDiagnostics()),
);
const deprecations = suggestions
  .flat()
  .filter((suggestion) => suggestion.reportsDeprecated && suggestion.fileName);

if (deprecations.length > 0) {
  console.log(formatDiagnostics(deprecations, api));
  console.log(`Found ${deprecations.length} deprecated usage(s)`);
  process.exitCode = 1;
}
