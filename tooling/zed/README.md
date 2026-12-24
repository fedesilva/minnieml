# MinnieML for Zed

Syntax highlighting, bracket matching, outline entries, and indentation rules for
`.mml` files, with diagnostics, hover information, definitions, implementations, references, and
workspace symbols from `mmlc lsp`.

## Protocol navigation

Zed uses its native language-server navigation actions for MML. With the cursor
on the relevant name or operator, open the command palette and run:

| Action | Protocol behavior |
| --- | --- |
| **editor: go to definition** | A member call opens the signature in its protocol. |
| **editor: go to implementation** | A protocol name lists its instances; a signature lists its implementations. |
| **editor: find all references** | An instance header finds uses of its members; a member finds only its implementation's uses. |

References from a protocol signature include uses across its instances. These actions
work for both functions and operators. The extension starts `mmlc lsp`; Zed enables
implementation navigation from the server's advertised capability, without custom
extension commands. See [Zed's native actions](https://zed.dev/docs/all-actions).

After updating the compiler, run **editor: restart language server**. Open
[protocol-functions.mml](../../mml/samples/protocol-functions.mml) and
[protocol-operators.mml](../../mml/samples/protocol-operators.mml); navigate from a call
to its signature, then list implementations without moving the selected caret and find references
from each one. Zed selects destination names with the caret at their end; navigation accepts that
position as well as a caret inside the name.
Use the protocol-log viewer to inspect the `textDocument/definition`,
`textDocument/implementation`, and `textDocument/references` requests.

## Verify

Install the Tree-sitter CLI (tested with 0.27.0), Node.js, and a C compiler. From the
repository root:

```sh
bash tooling/zed/test.sh
```

The script regenerates the parser, checks the syntax and recovery corpus, parses
reference programs, and compiles/runs every Zed query. It uses the repository's
ignored `build/` directory for the native parser cache. It does not launch Zed;
indentation and rendering still require an editor check.

After publishing the compiler, verify the navigation contract used by Zed's native
actions with:

```sh
python3 tooling/test-protocol-navigation.py
```

This launches the adapter's default `mmlc lsp` command, checks its advertised navigation
capabilities and exact definition, implementation, and reference responses for named
members and operators. It also chains requests from the ends of returned selections, then shuts
down. Use `--compiler /path/to/mmlc` to match a custom
`lsp.mml.binary.path`. The script tests the server contract, not Zed's GUI.

Check the language-server adapter with:

```sh
cargo fmt --manifest-path tooling/zed/Cargo.toml --check
cargo clippy --manifest-path tooling/zed/Cargo.toml --locked \
  --target wasm32-wasip2 --target-dir build/zed-target -- -D warnings
```

## Local installation

With Tree-sitter CLI 0.27+, Node.js, and Rust installed through rustup, run from
the repository root:

```sh
./tooling/install-zed-extension.sh
```

The script generates the parser from the current working files, compiles its C
sources and the Rust language-server adapter to WebAssembly, and copies the
plugin into Zed's installed extensions directory. It installs Rust's
`wasm32-wasip2` target if needed. Restart Zed and open an `.mml` file. No Git
operations or Python are involved. Rerun the same command after edits to update
the installed plugin.

Enable semantic highlighting in [Zed settings](#language-server) to color function
values and calls using compiler information. Zed leaves this disabled by default.

Tree-sitter downloads its WebAssembly build tools on first use and caches them
under the repository's ignored `build/zed-cache` directory. The compiled bundle
is also kept under `build/zed-minnieml`. Installation defaults to
`~/Library/Application Support/Zed` on macOS and `$XDG_DATA_HOME/zed` (or
`~/.local/share/zed`) on Linux. Set `ZED_DATA_DIR` for a custom Zed data directory.

The plugin is installed precompiled; do not use **Install Dev Extension** or Zed's
dev-extension rebuild command on its source folder. The empty grammar source
fields in the manifest are unused when loading the supplied WebAssembly file.
Use **zed: open log** to investigate loading errors.

## Compiler commands

These commands appear in Zed's task picker, not directly in the command palette.
Zed extension API 0.7.0 cannot register custom palette actions.

With a saved `.mml` file active, press **Cmd-Shift-P**, run **task: spawn**,
then search for `MML:` in the task picker.
The extension supplies these tasks in every project; no project task file is needed.

| VS Code command | Zed operation | Compiler command |
| --- | --- | --- |
| Restart Language Server | **editor: restart language server** | Zed restarts its managed server |
| Compile to Binary | **MML: Compile to Binary** | `mmlc <file>` |
| Compile as Library | **MML: Compile as Library** | `mmlc --target-type lib <file>` |
| Clean Build Directory | **MML: Clean Build Directory** | `mmlc clean` |
| Generate AST | **MML: Generate AST** | `mmlc ast <file>` |
| Generate IR | **MML: Generate IR** | `mmlc ir <file>` |

Compilation tasks save the current buffer and use its absolute file path. They run
from the active project's root and write to `build/`. Clean removes that entire
build directory. Avoid running clean while a compilation is in progress. Restart
the language server after clean to recreate its log file.

Tasks run the installed `mmlc` on the terminal's PATH independently of the language
server. They do not read `lsp.mml.binary.path`, `arguments`, or `env`. For a custom
compiler path or environment, use **zed: open project tasks** and define a task
with a distinct label and your command/environment, then bind that label instead.
Keep the compiler used by tasks and the language server aligned.

Use one LLVM installation for `clang`, `llvm-as`, `llvm-link`, `opt`, and `llc`.
On macOS with Homebrew LLVM, put its `bin` directory before Apple's tools in your
shell PATH, then restart Zed so its terminals inherit that environment:

```sh
export PATH="$(brew --prefix llvm)/bin:$PATH"
```

Apple Clang 21 combined with Homebrew LLVM 23 can fail executable generation with
`Unsupported stack probing method`; the complete Homebrew LLVM 23 toolchain passes
the command smoke check. The compiler also currently fails native builds when the
build-directory path contains spaces. These are compiler/toolchain limitations.

Results, compiler errors, the executed command, and the exit summary stay in the
terminal. AST and IR commands print their output paths; open those files through
Zed's file finder. These operations do not automatically open generated files.

For optional shortcuts, add entries to **zed: open keymap**:

```json
[
  {
    "context": "Editor && language == MinnieML",
    "bindings": {
      "alt-m b": ["task::Spawn", { "task_name": "MML: Compile to Binary" }],
      "alt-m l": ["task::Spawn", { "task_name": "MML: Compile as Library" }],
      "alt-m c": ["task::Spawn", { "task_name": "MML: Clean Build Directory" }],
      "alt-m a": ["task::Spawn", { "task_name": "MML: Generate AST" }],
      "alt-m i": ["task::Spawn", { "task_name": "MML: Generate IR" }],
      "alt-m r": "editor::RestartLanguageServer",
      "alt-m o": ["task::Spawn", { "task_name": "MML: Follow Server Log" }],
      "alt-m p": "dev::OpenLanguageServerLogs"
    }
  }
]
```

See [Zed tasks](https://zed.dev/docs/tasks) for task overrides and keybindings.

## Logs

- **dev: open language server logs** opens Zed's protocol-log viewer. Select the
  MinnieML server; enable RPC tracing there when investigating requests, responses,
  or diagnostic notifications. Reproduce the issue after enabling tracing.
- **MML: Follow Server Log** in **task: spawn** shows the last 200 lines of
  `build/lsp/server.log` and follows new messages. This contains the compiler's
  server startup, document processing, diagnostic counts, and errors, including
  debug messages. Stop following with Ctrl-C. Before the server creates its log,
  `tail` reports the missing file and waits for it. `-F` follows log replacement
  after restart/rotation. The path assumes the server uses the project root as
  its working directory and the default build directory.
- **zed: open log** shows Zed's own log, useful for extension-loading and server
  launch failures.
- Compiler task output stays in its terminal tab; it is separate from server logs
  because tasks invoke the CLI directly.

MML writes its detailed log to a file, not to the protocol stream. Cleaning
`build/` removes that file; the running server retains its old file handle until
restarted. Use **editor: restart language server** after clean, then reopen or
continue the follow-log task. See [Zed's actions](https://zed.dev/docs/all-actions)
for the native log-viewer and restart commands.

## Grammar scope

The reusable grammar lives in `../tree-sitter-mml`. Its generated C parser and
headers are included as the parser's generated sources. The handwritten scanner
in `src/scanner.c` recognizes Float and Double literals and nested documentation
comments. Run `tree-sitter generate` from the grammar directory to regenerate
the other `src/` files.

Expressions retain a flat sequence of terms, matching the compiler's parsing
strategy. The editor grammar does not assign precedence to user-defined operators
or decide which identifiers are calls. LSP semantic tokens can supply that detail
when enabled in Zed settings.

This is an editing grammar, not a replacement validator: it accepts block comments
throughout source, generic native attribute values, and syntactically complete
bodies that may fail compiler checks. The compiler remains responsible for
declaration restrictions, types, ownership, and native attribute validation.

## Language server

Install `mmlc` separately and make it available on your shell's PATH. The adapter
launches `mmlc lsp` and inherits the project's shell environment, including the
Java configuration used by the compiler launcher. If `mmlc` is elsewhere, set
its absolute path in Zed settings:

```json
{
  "lsp": {
    "mml": {
      "binary": {
        "path": "/absolute/path/to/mmlc",
        "arguments": ["lsp"]
      }
    }
  }
}
```

`arguments` replaces the default `["lsp"]`; `binary.env` can override individual
environment variables. Use **editor: restart language server** after changing
the compiler or its settings. Zed's language-server logs show startup errors.
The adapter uses Zed extension API 0.7.0 and was tested with Zed 1.24.3.

For semantic highlighting, add this to Zed settings:

```json
{
  "languages": {
    "MinnieML": { "semantic_tokens": "combined" }
  }
}
```

The compiler currently supplies diagnostics, hover, definitions, implementations, references,
workspace symbols, and semantic tokens. It does not advertise completion,
renaming, or formatting. Zed's outline continues to use the Tree-sitter query.

References: [Zed language extensions](https://zed.dev/docs/extensions/languages),
[Zed extension development](https://zed.dev/docs/extensions/developing-extensions),
and the [MML parser](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/parser).
