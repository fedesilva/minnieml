# MinnieML Neovim Plugin

Syntax highlighting and LSP support for MinnieML (`.mml`) files in Neovim.

## Features

- **LSP support** (requires [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)):
  - Diagnostics (parse and semantic errors)
  - Hover (type information)
  - Go to definition
  - Go to implementation
  - Find references
  - Semantic tokens (rich syntax highlighting)

- **Syntax highlighting** for all MML language constructs:
  - Keywords: `fn`, `let`, `op`, `type`, `module`, `inline`, `protocol`, `instance`, contextual `where`, `if`/`then`/`else`
  - Comments: line comments (`//`) and documentation comments (`/* ... */`)
  - Operators: symbolic (`+`, `-`, `==`, etc.) and alphanumeric (`and`, `or`, `not`)
  - Literals: strings, integers, floats, doubles, booleans
  - Types: uppercase identifiers (`Int`, `String`, `Bool`, etc.)
  - Metal annotations: `@metal:repr`, `@metal:ffi`, `@metal:tpl`
  - Special constants: `()`, `???`, `_`

- **LSP commands** for compiling, cleaning, AST/IR generation, and server restart

- **File type detection** for `.mml` files
- **Comment toggling**: buffer-local `//` comments and optional Comment.nvim line/block support
- Syntax highlighting works with Neovim and Vim 7.0+; navigation requires Neovim's LSP client
  and nvim-lspconfig

## Installation

### Method 1: Manual Installation

Copy the plugin files to your Neovim configuration directory:

```bash
# Determine your Neovim config directory
# Usually: ~/.config/nvim (Linux/macOS) or ~/AppData/Local/nvim (Windows)

# Create directories if they don't exist
mkdir -p ~/.config/nvim/ftdetect
mkdir -p ~/.config/nvim/ftplugin
mkdir -p ~/.config/nvim/syntax
mkdir -p ~/.config/nvim/after/plugin

# Copy the files
cp ftdetect/mml.vim ~/.config/nvim/ftdetect/
cp ftplugin/mml.vim ftplugin/mml.lua ~/.config/nvim/ftplugin/
cp syntax/mml.vim ~/.config/nvim/syntax/
cp after/plugin/mml_lsp.lua ~/.config/nvim/after/plugin/
```

No restart required - Neovim will automatically load the syntax when you open a `.mml` file.

### Method 2: Using the Install Script

From the project root:

```bash
./tooling/install-nvim-syntax.sh
```

The script will:
- Detect your Neovim config directory
- Copy the plugin files to the correct locations
- Verify the installation
- Provide usage instructions

### Method 3: Plugin Manager (Recommended for Development)

If you use a plugin manager like [lazy.nvim](https://github.com/folke/lazy.nvim), [packer.nvim](https://github.com/wbthomason/packer.nvim), or [vim-plug](https://github.com/junegunn/vim-plug), you can add this as a local plugin:

#### lazy.nvim

```lua
{
  dir = "~/Workshop/mine/mml/mml/tooling/nvim-syntax",
  name = "mml-syntax",
  ft = "mml",  -- Load only for .mml files
}
```

#### packer.nvim

```lua
use {
  "~/Workshop/mine/mml/mml/tooling/nvim-syntax",
  ft = "mml",
}
```

#### vim-plug

```vim
Plug '~/Workshop/mine/mml/mml/tooling/nvim-syntax'
```

## Commands

The following user commands are available when the MML LSP server is running:

| Command | Description |
|---|---|
| `:MmlRestart` | Restart the MML LSP server |
| `:MmlCompile` | Compile the current file to a binary |
| `:MmlCompileLib` | Compile the current file as a library |
| `:MmlClean` | Clean the build directory |
| `:MmlAst` | Generate and display the AST |
| `:MmlIr` | Generate and display LLVM IR |
| `:MmlDefinition` | Go to a definition or protocol-member signature |
| `:MmlImplementation` | List a protocol's instances or a signature's implementations |
| `:MmlReferences` | Find references to the selected declaration |

## Keybindings

Default keybindings are set buffer-locally when the MML LSP server attaches:

| Keybinding | Command | Description |
|---|---|---|
| `<leader>mr` | `:MmlRestart` | Restart LSP server |
| `<leader>mce` | `:MmlCompile` | Compile to binary |
| `<leader>mcl` | `:MmlCompileLib` | Compile as library |
| `<leader>mK` | `:MmlClean` | Clean build directory |
| `<leader>ma` | `:MmlAst` | Show AST |
| `<leader>mi` | `:MmlIr` | Show IR |
| `<leader>mgd` | `:MmlDefinition` | Go to definition |
| `<leader>mgi` | `:MmlImplementation` | Go to implementation |
| `<leader>mgr` | `:MmlReferences` | Find references |

Navigation delegates to Neovim's native LSP actions and location lists. It uses the
MML server attached to the current buffer. Definition on a protocol-member call
opens its signature. Implementation on a protocol name lists its concrete instances;
on a signature it lists the corresponding members. References on an instance header
finds uses of its members; on an individual member it keeps that implementation's
scope. Signature references include all instances. Functions and operators follow
the same rules.

Open [protocol-functions.mml](../../mml/samples/protocol-functions.mml) and
[protocol-operators.mml](../../mml/samples/protocol-operators.mml) to exercise these
actions. Restart the server after updating `mmlc`.

## Usage

Once installed, syntax highlighting will activate automatically when you open any `.mml` file.

### Verification

Open a `.mml` file in Neovim and run:

```vim
:set filetype?
```

You should see: `filetype=mml`

### Testing

Run the contextual constraint and numeric highlighting tests in Neovim without LSP.

```sh
NVIM_LOG_FILE=/dev/null nvim --headless -u NONE -i NONE -l tooling/nvim-syntax/test/syntax.lua
```


Verify filetype comment settings and cleanup without optional plugins:

```sh
NVIM_LOG_FILE=/dev/null nvim --headless -u NONE -i NONE -l tooling/nvim-syntax/test/comments.lua
```

To also exercise real Comment.nvim line and block toggles, set `COMMENT_NVIM` to
its checkout directory when running that command.

From the repository root, verify command and keymap wiring without a running server:

```sh
NVIM_LOG_FILE=/dev/null nvim --headless -u NONE -l tooling/nvim-syntax/test/navigation.lua
```

This checks all three native navigation calls, MML-client attachment, and buffer-local
maps. Compiler navigation destinations are covered by the compiler's LSP tests.

After publishing the compiler, run `python3 tooling/test-protocol-navigation.py` from
the repository root. This starts the same `mmlc lsp` command as the plugin and verifies
its capabilities and exact navigation responses. Use `--compiler /path/to/mmlc` if
your lspconfig setup specifies another compiler.

Exercise the plugin through Neovim's real LSP client and native navigation UI with:

```sh
XDG_STATE_HOME="$PWD/build/nvim-test-state" NVIM_LOG_FILE=/dev/null \
  nvim --headless -u NONE -l tooling/nvim-syntax/test/navigation-server.lua
```

The test uses the plugin's server command with Neovim's built-in client, checks exact
cursor and quickfix destinations, and navigates after an unsaved source edit. Set
`MMLC=/path/to/mmlc` to select another published compiler. Its lspconfig setup boundary
is replaced by a small test adapter; native LSP requests and navigation are real.

Open one of the sample files to see the syntax highlighting in action:

```bash
nvim mml/samples/hello.mml
nvim mml/samples/factorial.mml
nvim mml/samples/cond1.mml
```

## Customization

### Comment toggling

Enable filetype plugins (`:filetype plugin on`) to load MML's `commentstring` and
`comments` settings. Comment.nvim is optional; when available, the MML filetype
plugin registers `//` line comments and `/* ... */` block comments. Existing custom
Comment.nvim settings for MML are preserved. With Comment.nvim's default mappings,
use `gcc` for a line and `gbc` for a block comment.

When no custom Comment.nvim `pre_hook` is configured, MML supplies one that returns
its registered comment strings directly. This avoids Comment.nvim's missing-parser
lookup failure on Neovim 0.12. If you supply your own `pre_hook`, return the MML
comment string there (`require('Comment.ft').get('mml', ctx.ctype)`) for MML buffers.

After updating a manual installation, rerun the installer and reopen Neovim.
Check `:setlocal commentstring?` in an MML buffer; it should show `// %s`.

### Adjusting Colors

The plugin uses standard Vim highlight groups, so it will respect your color scheme. If you want to customize MML-specific highlighting, add to your `init.vim` or `init.lua`:

**Vim script:**
```vim
" After your colorscheme is loaded
hi mmlKeyword guifg=#ff0000
hi mmlType guifg=#00ff00
hi mmlOperator guifg=#0000ff
```

**Lua:**
```lua
vim.cmd([[
  hi mmlKeyword guifg=#ff0000
  hi mmlType guifg=#00ff00
  hi mmlOperator guifg=#0000ff
]])
```

### Available Highlight Groups

The following MML-specific highlight groups are defined:

- `mmlComment` - line and block comments
- `mmlDocComment` - documentation comments
- `mmlKeyword` - language keywords
- `mmlConditional` - if/then/else
- `mmlBoolean` - true/false
- `mmlConstant` - (), ???, _
- `mmlOperator` - operators
- `mmlString` - string literals
- `mmlNumber` - integer literals
- `mmlFloat` - float literals
- `mmlDouble` - double literals such as `0.01D` and `.5D`. This group links directly to
  `Float`, so customizing `mmlFloat` leaves doubles unchanged.
- `mmlType` - type identifiers
- `mmlNative` - @metal:repr, @metal:ffi, and @metal:tpl annotations
- `mmlIdentifier` - variable/function names
- `mmlFunction` - function definitions

## Troubleshooting

### Syntax highlighting not working

1. Verify the filetype is set:
   ```vim
   :set filetype?
   ```
   Should show `filetype=mml`. If not, manually set it:
   ```vim
   :set filetype=mml
   ```

2. Check if the syntax files are loaded:
   ```vim
   :scriptnames
   ```
   Look for `ftdetect/mml.vim` and `syntax/mml.vim` in the output.

3. Ensure files are in the correct location:
   ```bash
   ls ~/.config/nvim/ftdetect/mml.vim
   ls ~/.config/nvim/syntax/mml.vim
   ```

4. Verify syntax highlighting is enabled globally:
   ```vim
   :syntax on
   ```

### Colors look wrong

Make sure you have a color scheme loaded. Add to your config:

```vim
colorscheme default  " or your preferred scheme
```

## Technical Details

- **Implementation**: Pure Vim regex-based syntax
- **Syntax priority**: Keywords > Types > Identifiers > Operators
- **Comment support**: Line comments (`//`) and nested doc comments (`/* ... */`)
- **Operator precedence**: Not implemented in syntax layer (handled by parser)

## Prerequisites

- **For LSP support**:
  - [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) must be installed
  - `mmlc` must be in your PATH (run `sbtn mmlcPublishLocal` from the MML repo)

## Future Enhancements

Potential improvements for the future:

- **Tree-sitter grammar** for more advanced features (code folding, textobjects)
- **Indentation rules** (`indent/mml.vim`)
- **Code folding** based on function/module boundaries

## License

Part of the MinnieML project.
