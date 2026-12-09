import { Parser, Language, Query } from "./tree-sitter.js";

async function initialize() {
  await Parser.init();
  const grammar = await fetch("mml.wasm").then(response => response.arrayBuffer());
  const language = await Language.load(new Uint8Array(grammar));
  const rules = await fetch("highlights.scm").then(response => response.text());
  return { parser: new Parser().setLanguage(language), query: new Query(language, rules) };
}

function tokens({ parser, query }, source) {
  const tree = parser.parse(source);
  try {
    return query.captures(tree.rootNode).flatMap(({ name, node }) => {
      const kind = name.split(".")[0];
      if (["variable", "property", "punctuation"].includes(kind)) return [];
      return [[kind, node.startIndex, node.endIndex]];
    });
  } finally {
    tree.delete();
  }
}

// Only the extension worker compiles WebAssembly. GitHub receives no extension resources.
let runtime;
chrome.runtime.onMessage.addListener(({ sources }, sender, respond) => {
  if (!Array.isArray(sources)) return;
  (runtime ??= initialize())
    .then(engine => respond({ blocks: sources.map(source => tokens(engine, source)) }))
    .catch(error => {
      runtime = undefined;
      respond({ error: String(error) });
    });
  return true;
});
