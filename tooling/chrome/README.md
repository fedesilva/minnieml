# MinnieML for GitHub

Chrome highlights `.mml` files and Markdown fences tagged `mml` or `minnieml` on
github.com. The extension uses MinnieML's Tree-sitter parser and Zed highlight queries
locally in an extension worker with WebAssembly enabled. CSS highlights leave GitHub's text, links, selection and copy controls intact.

## Install

1. From the repository root, run `bash tooling/chrome/build.sh`. The build uses Zig
   (tested with 0.13.0), curl, shasum and tar. It downloads a pinned web-tree-sitter runtime.
2. Open `chrome://extensions` and enable **Developer mode**.
3. Click **Load unpacked** and select `build/chrome-mml`. Refresh open GitHub tabs.

If you already have a built ZIP, unzip it and select the folder containing
`manifest.json` in step 3. After rebuilding, click **Reload** on the extension and refresh the GitHub tab.
If colors are missing, check that Chrome allows the extension on github.com and look
for “MinnieML highlighting failed” in the tab’s developer console.

## Quick check

Open [N-Queens](../../benchmark/nqueens.mml) and check function names, numbers and
comments. Navigate to the [style guide](../../docs/mml-style-guide.md) in the same tab.
MML examples should have colors and plain text examples should stay unchanged.
Try switching themes and copying a multiline example.

Only rendered file views and explicitly tagged Markdown blocks are supported.
Examples labeled Rust, including those in the repository README, keep GitHub's colors.
