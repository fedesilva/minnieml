(() => {
  const languages = ["mml", "minnieml"];
  const fences = languages.flatMap(lang => [
    `[data-language="${lang}" i] pre`,
    `[class~="highlight-source-${lang}" i] pre`,
    `pre[class~="language-${lang}" i]`,
    `pre:has(code[class~="language-${lang}" i])`,
    `pre:has(code[lang="${lang}" i])`,
    `pre[lang="${lang}" i]`
  ]).join(",");
  const styles = new Map(
    "keyword operator function type attribute string comment number boolean constant"
      .split(" ").map(name => [name, new Highlight()])
  );

  async function initialize() {
    const url = path => chrome.runtime.getURL(path);
    const { Parser, Language, Query } = await import(url("tree-sitter.js"));
    await Parser.init({ locateFile: url });
    const language = await Language.load(url("mml.wasm"));
    const rules = await fetch(url("highlights.scm")).then(response => response.text());
    return { parser: new Parser().setLanguage(language), query: new Query(language, rules) };
  }

  // Keep GitHub's markup intact. Map parser offsets back to the original text nodes.
  function paint(lines, { parser, query }) {
    const nodes = [];
    let source = "";
    for (const line of lines) {
      const walker = document.createTreeWalker(line, NodeFilter.SHOW_TEXT);
      for (let node = walker.nextNode(); node; node = walker.nextNode()) {
        nodes.push({ node, start: source.length });
        source += node.data;
      }
      source += "\n";
    }

    const tree = parser.parse(source);
    try {
      let first = 0;
      for (const capture of query.captures(tree.rootNode)) {
        const style = styles.get(capture.name.split(".")[0]);
        if (!style) continue;
        const { startIndex, endIndex } = capture.node;
        while (first < nodes.length && nodes[first].start + nodes[first].node.length <= startIndex) {
          first++;
        }
        for (let i = first; i < nodes.length && nodes[i].start < endIndex; i++) {
          const { node, start } = nodes[i];
          const range = new Range();
          range.setStart(node, Math.max(0, startIndex - start));
          range.setEnd(node, Math.min(node.length, endIndex - start));
          style.add(range);
        }
      }
    } finally {
      tree.delete();
    }
  }

  const fileLines = ".react-file-line, td.blob-code .blob-code-inner";
  let runtime;
  let pending = false;
  async function refresh() {
    if (pending) return;
    pending = true;
    try {
      const isFile = () => /^\/[^/]+\/[^/]+\/blob\/.+\.mml$/i.test(location.pathname);
      if (!runtime && !isFile() && !document.querySelector(fences)) return;
      const engine = await (runtime ??= initialize());
      for (const [name, style] of styles) {
        style.clear();
        CSS.highlights.set("mml-" + name, style);
      }
      if (isFile()) {
        const lines = document.querySelectorAll(fileLines);
        if (lines.length) paint(lines, engine);
      }
      for (const block of document.querySelectorAll(fences)) paint([block], engine);
    } finally {
      pending = false;
    }
  }

  let timer;
  function schedule() {
    clearTimeout(timer);
    timer = setTimeout(refresh, 100);
  }
  // Ignore unrelated updates such as timestamps and menus.
  const targets = "pre, " + fileLines;
  function touchesCode(change) {
    const parent = change.target.nodeType === Node.TEXT_NODE
      ? change.target.parentElement : change.target;
    if (parent?.closest(targets)) return true;
    return [...change.addedNodes, ...change.removedNodes].some(node =>
      node.nodeType === Node.ELEMENT_NODE && (node.matches(targets) || node.querySelector(targets))
    );
  }
  new MutationObserver(changes => {
    if (changes.some(touchesCode)) schedule();
  }).observe(document.body, {
    childList: true, subtree: true, characterData: true
  });
  document.addEventListener("turbo:load", schedule);
  refresh();
})();
