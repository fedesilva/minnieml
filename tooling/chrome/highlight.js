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

  // Keep GitHub's markup intact. Map parser offsets back to the original text nodes.
  function readBlock(lines) {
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

    return { source, nodes };
  }

  function paint({ nodes }, tokens) {
    let first = 0;
    for (const [kind, startIndex, endIndex] of tokens) {
      const style = styles.get(kind);
      if (!style) continue;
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
  }

  const fileLines = ".react-file-line, td.blob-code .blob-code-inner";
  let revision = 0;
  async function refresh() {
    const current = ++revision;
    const blocks = [];
    if (/^\/[^/]+\/[^/]+\/blob\/.+\.mml$/i.test(location.pathname)) {
      const lines = document.querySelectorAll(fileLines);
      if (lines.length) blocks.push(readBlock(lines));
    }
    for (const block of document.querySelectorAll(fences)) blocks.push(readBlock([block]));

    for (const style of styles.values()) style.clear();
    if (!blocks.length) return;
    try {
      const result = await chrome.runtime.sendMessage({ sources: blocks.map(b => b.source) });
      if (revision !== current) return;
      if (result.error) throw new Error(result.error);
      blocks.forEach((block, i) => paint(block, result.blocks[i]));
      for (const [name, style] of styles) CSS.highlights.set("mml-" + name, style);
    } catch (error) {
      console.error("MinnieML highlighting failed", error);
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
  }).observe(document.documentElement, {
    childList: true, subtree: true, characterData: true
  });
  document.addEventListener("turbo:load", schedule);
  refresh();
})();
