#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=../../build/chrome-mml
mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

printf 'Downloading and verifying the web-tree-sitter runtime...\n'
curl -fsSL https://registry.npmjs.org/web-tree-sitter/-/web-tree-sitter-0.25.10.tgz -o "$tmp/web.tgz"
echo "6636457aca5e6945fb73671362ae19c9c4e513bb516a53d58c4a2b4d12533e0f  $tmp/web.tgz" | shasum -a 256 -c -

printf 'Copying the runtime, extension files and highlight queries...\n'
tar -xzf "$tmp/web.tgz" -C "$tmp" package/{tree-sitter.js,tree-sitter.wasm,LICENSE}
cp "$tmp"/package/* "$out/"
cp manifest.json worker.js highlight.js colors.css ../zed/languages/mml/highlights.scm "$out/"

# Build the checked-in parser as a WebAssembly side module.
printf 'Compiling the MinnieML parser to WebAssembly...\n'
src=../tree-sitter-mml/src
for unit in parser scanner; do
  zig cc -target wasm32-wasi -Os -fPIC -I"$src" -c "$src/$unit.c" -o "$tmp/$unit.o"
done
zig wasm-ld -shared --no-entry --export=tree_sitter_mml --import-memory \
  --allow-undefined "$tmp/parser.o" "$tmp/scanner.o" -o "$out/mml.wasm"

printf '\nBuilt MinnieML for GitHub.\n'
printf 'Open chrome://extensions, enable Developer mode and click Load unpacked.\n'
printf 'Select this folder:\n'
(cd -P "$out" && pwd -P)
