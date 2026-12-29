# MML Changelog

Durable product changes belong here. Current task state belongs in task files.

## 2026-12-29

- Check array element borrows across calls with one summary for each function. Recursions that
  exchange arrays or structs, and callbacks that capture each other, now get an answer. An error
  inside a function names the call that causes it.
- Refuse a call that can replace the array slot of the closure that it runs.
- Let a recursive function call the functions in an array parameter.
- Parse each statement of a sequence once. Blocks with many `let` bindings parse much faster.
- Add `mml/samples/array-borrows.mml`, which shows what the borrow checker accepts and refuses.

## 2026-12-28

- Correct array borrow checks that accepted reads of freed elements or refused valid programs.
- Report a function and a top-level `let` with the same name as a duplicate definition.
- Highlight `Array T` types, array literals, `xs.[i]` and `xs.![i]` in Zed.
- Keep the planets of the n-body benchmarks in `Array Body`.

## 2026-12-27

- Replace `IntArray`, `StringArray`, `FloatArray` and `DoubleArray` with the generic `Array T`.
  Build arrays with literals, `array_init` or `array_new`, and get the slot count with `length xs`.
- Read and replace elements with `xs.[i]` and `xs.[i] = value`. Skip the bounds check with
  `xs.![i]` and `xs.![i] = value`.
- Refuse the use of a borrowed element after a write to its array.
- Define `Int` arithmetic for every operand. Addition, subtraction, multiplication and negation
  wrap, and shifts use the low five bits of the count. Division and remainder by zero panic, and
  so does `-2147483648 / -1`.
- Check array bounds with one unsigned comparison. LLVM removes it from the checked matrix
  multiplication loops.
- Compile Rust benchmarks with `-C target-cpu=native`, like the C and MML versions.

## 2026-12-25

- Add by-name parameters with `=>`. Each read evaluates the argument again.
  Boolean `and` and `or` skip their right operand when the left decides the result.
- Preserve by-name parameters in function types, editor displays and syntax
  highlighting. Show repeated evaluation and short-circuiting in runnable samples.
- Track captured values by binding identity so shadowed names keep separate
  ownership and cleanup. Reject borrowed closures that escape module initialization.

## 2026-12-24

- Make `float_to_int` and `double_to_int` panic on NaN, either infinity, or a
  result outside the signed 32-bit range after truncation toward zero.
- Report one error over the whole malformed numeric literal in cases such as
  `1coco`, `1.5x` and `1.5Dx`. Keep adjacent operators and type annotations
  separate so the compiler can report errors in them too.
- Remove the 12 no-TCO sieve and matrix benchmarks. Compare O0 through O3
  with self-tail-call optimization enabled and use 10,000,000 for every sieve run.
- Move standard library injection into `semantic.stdlib`. Share the builders for
  native functions, conversions and Clone helpers while preserving declaration
  order, binding IDs and ownership annotations.

## 2026-12-23

- Add `Double` literals, arithmetic, comparisons and numeric conversions. Support
  `sqrt`, `fabs` and fixed-precision output for both `Float` and `Double`.
- Add `DoubleArray` with checked and unchecked access, length and explicit cloning.
  Share bounds checks across all four native array types.
- Document Double literals, operators, conversions, fixed-precision output and
  array access. Mirror `Num Double`, the Double conversions and both
  `FloatingPointMath` instances in the reference prelude.
- Highlight Double literals such as `0.01D` and `.5D` in Zed, Chrome, VS Code and
  Neovim. Preserve leading-dot decimals next to identifiers, as in `f.5D`.
- Add the Benchmarks Game n-body benchmark in checked and unchecked MML and C,
  Rust and Go. The benchmark suite checks both reference workloads and times
  all six implementations.
- Internalize linked executables before LLVM optimization so it can propagate
  module values. Give non-public module bindings internal linkage and emit
  directly initialized Int, Bool and String literals as read-only constants.

## 2026-11-20

- Protocol functions and operators can declare member-local type variables and constraints.
  Instances inherit both. Calls infer or explicitly supply the member types, including in
  generic callers, callbacks, and partial applications.
- Editor navigation follows member-local type variables to their written declarations, including
  from instance bodies with omitted annotations. VS Code, Neovim, and Zed highlight member
  `where` clauses, and the compiler's AST output shows each member's variables and constraints.

## 2026-11-16

- Support contextual protocol and function `where` highlighting in VS Code and Neovim, including
  multiline headers, comments, and ordinary identifiers named `where`. VS Code also recovers
  declaration highlighting after incomplete parameter lists.
- Fix definition and reference navigation on local-binding type annotations and include written
  local-function result annotations in reference selection and results.

- Add hover, definition, references, implementation navigation, and semantic tokens for written
  protocol prerequisites. Share constraint handling with generic functions and include written
  prerequisites in AST output. Document declaration checks and transitive requirements.
- Parse protocol and top-level/local function `where` clauses in Tree-sitter, with Zed
  highlighting and recovery tests for incomplete requirements.
- Mark assembled local-function binding types as derived, so editor tokens include their
  written parameter and return annotations once.

## 2026-11-15

- Keep the use-after-move demonstration commented in the partial-application ownership sample.

- Emit `add nsw` and `mul nsw` for Int addition and multiplication in the injected Num
  instance and prelude templates.

- Validate protocol prerequisites transitively and require accepted prerequisite instances for
  the same concrete type, independently of declaration order or use. Reject cycles, duplicate
  requirements, and repeated `where` entries for one variable. Generic functions can use implied
  members and forward to weaker requirements while preserving same-name ambiguity.

- Support MML line and block comment toggling in Comment.nvim, with buffer-local comment
  settings and a default MML pre-hook that avoids missing-parser failures on Neovim 0.12.
  Include the filetype plugins in manual installation and the installer.

- Add a bounds-checked C matrix multiplication benchmark with the same 500×500 workload
  as the naive baseline, included in both matrix multiplication timing targets.

- Keep generic specialization additive: retain checked declarations in the module and its existing
  index, add concrete instances, and preserve source identities for editor queries. Executable
  lowering excludes templates; editor support does not retain a second module tree.

- Resolve names in generic type-argument prefixes as types even when they also name constructors.
  `identity String` and `identity Person` select concrete functions without ambiguity. Invalid
  type applications report their type errors without retrying constructor-value application.

## 2026-11-14

- Execute generic functions through concrete instantiation, reusing resolved specializations and
  selecting constrained protocol members. Preserve local captures and existing callable ownership;
  diagnose changing-type recursion, including cached and function-value dependencies. Retain checked
  source declarations for editor queries and provide a runnable generic-functions sample and guide.

- Check generic function bodies against rigid type variables and declared protocol requirements.
  Infer or validate explicit type arguments at calls and function-value uses, including callbacks
  and local functions. Preserve concrete-use metadata for specialization. Generic checking is
  verified through phase APIs; executable generic modules are guarded until concrete instantiation.

- Resolve generic signature variables and protocol constraints with lexical binder identities.
  Share identity-based type substitution with protocol instantiation, preserving nested binders
  and source evidence. Generic resolution is verified at the phase boundary; executable generic
  modules remain guarded until type checking and instantiation are available.

## 2026-11-13

- Parse generic function signatures, `where` constraints, and explicit type-argument candidates,
  preserving source spans, malformed-input recovery, and editor access. Retain ambiguous
  constructor/type arguments for semantic resolution. Generic syntax receives an unsupported-feature
  diagnostic and prevents executable lowering until generic checking and instantiation are available.

## 2026-11-06

- Infer local protocol partial applications from initializer and later-call arguments together,
  retaining constraints from every use. Preserve conflicting concrete types and their source sites.

- Report protocol conflicts at the initializer and missing implementations at the affected calls.
  Keep useful dependent diagnostics at distinct source uses in CLI and editor output, while
  coalescing repeated reports and suppressing generated recovery noise. Preserve raw diagnostic
  evidence and cause links.

## 2026-11-05

- Navigate protocol calls to their signatures, list concrete implementations, and find references
  scoped to an instance or member in VS Code, Zed, and Neovim. Support functions and operators,
  pending editor changes, and chained navigation from Zed's selected destination names.

- Represent compiler failures with typed reasons and structured context across parsing, semantics,
  ownership, closures, code generation, and tool execution. Share message wording across CLI,
  editor diagnostics, and plain API output while preserving nested errors and source evidence.
  Distinguish missing tools, process-start failures, and unsuccessful exits without matching text.

- Execute the custom path selected by `run --output`, including relative filenames and paths
  containing spaces. Share executable-path selection with linking to avoid launching stale
  default outputs, while preserving default naming and explicit-target suffixes.

- Decode file URIs in editor binary, library, AST, and IR commands so escaped filenames
  resolve to the intended files. Preserve raw filesystem paths, including relative filenames
  beginning with `file:`.

## 2026-11-04

- Compile successfully with spaced build-directory paths by passing LLVM assembly, runtime
  bitcode linking, and optimized IR emission arguments as lists. Preserve path boundaries
  through the shared toolchain runner.

- Clarify that dropping a Buffer discards pending output. Call `flush(b)` explicitly
  before dropping it to write that output.

- Parse nested groups and tuples through shared parenthesized contents, then attach field
  selections without reparsing the base. Bound parser work for nested expressions while
  preserving annotations, source spans, grouping, and malformed-input recovery.

- Show moved-capture and visibility diagnostic payloads at their offending references in the
  editor. Match semantic error variants exhaustively for source ranges and messages so missing
  mappings fail compilation.

- Encode string literals as UTF-8, sharing bytes between LLVM constants and String lengths
  for global and expression values. Document byte-based string lengths and offsets.
  [Verification](history/utf8-string-literals.md).

## 2026-11-03

- Initialize StringArray slots to empty Strings so unfilled and partially filled arrays support
  reads, cloning, and destruction. Document the initialization contract.

- Bound buffered output to its fixed allocation, splitting oversized string and numeric payloads
  across flushes. Share capacity handling with newline and byte writes, preserving output order
  even with one-byte buffers.

- Centralize type, destruction-target, application, and source-span queries in `ast.queries`.
  Separate registry-backed Clone selection from call construction, and share application traversal
  between semantic analysis and code generation while retaining availability and ownership policy.

- Share canonical alias traversal with editor field navigation. Follow cached and grouped aliases,
  stop alias cycles, and preserve resolved type identity over same-name struct recovery. Retain
  source-name recovery for incomplete editor indexes.

## 2026-11-01

- Share value-scope construction and declaration name matching through `ast.queries`. Reuse source
  names across semantic diagnostics and editor lookup, and remove redundant registry lookup and
  arity-filtering code. Preserve candidate order, shadowing, strict index validation, and rejection
  causes; exercise operator selection through the production grouping path.

- Centralize declaration metadata, source names, and recorded instance implementation IDs in
  `ast.queries.DeclarationQueries`, and place operator queries in the same package. Preserve
  lookup, grouping, recovery, and entry-point behavior; document the boundary between AST facts
  and registry associations.

- Reuse operator grouping outcomes within each expression-rewriting decision for selection and
  conflict diagnostics. Remove redundant query adapters while preserving precedence, candidate
  identities, bare operator values, and diagnostic causes.

## 2026-10-31

- Share operator candidate and grouping queries between coherence checking and expression rewriting.
  Return explicit absent, coherent, and conflicting outcomes while preserving candidate order,
  arity filtering, recovery, unresolved protocol signatures, and diagnostic causes.

- Represent operator grouping with mandatory precedence and associativity in `BindingKind.Operator`.
  Preserve source defaults and protocol inheritance; compare complete grouping values in coherence
  checks. Document the metadata representation.

- Infer typed holes from their own annotations, including function returns and value bindings,
  while rejecting annotations that conflict with the surrounding expected type.

## 2026-10-30

- Require explicit `^` copies when globals enter consuming arguments, owning fields and returns,
  move captures, or consuming partial applications. Preserve global origins through aliases,
  nested fields, conditionals, and proven helpers. Accept direct and aliased static returns
  while rejecting borrowed-parameter escapes; retain ordinary borrowing and scalar copies.
  Update ownership documentation and executable examples.

- Add explicit borrowing Clone (`^`) for native values and eligible concrete structs.
  Generate nested copies through registered instances, require owned Clone results, and use
  ordinary callable lowering for capture promotion. Document Clone syntax and ownership.

## 2026-10-28

- Add ToString instances for scalar values, String, CString, and Unit, with owned string results.
  Reuse canonical instances for aliases and migrate samples, benchmarks, and MML fixtures to to_str.

- Display every remaining concrete alternative in insufficient-information and ambiguous
  protocol-selection errors, including callable types and protocol names in CLI and editor output.

- Show the annotation fallback beside unannotated bindings in the named-function and operator
  protocol samples.

- Infer one concrete protocol function from later local uses, aliases, branches, and known
  consumer types. Preserve explicit constraints and diagnose unresolved or conflicting uses.
  Document the local inference boundary and ordinary ownership rules of selected members.

- Share the construction of remaining callable types in ordinary application checking and
  protocol selection, preserving return types and source locations.

## 2026-10-27

- Align the placeholder prelude with the injected standard library: Num instances for Int and
  Float, runtime helpers, native symbols, and ownership annotations. Identify its reference-only
  native type spellings.

- Keep lambda inference tied to resolved bindings across shadowing and preserve external symbols
  for native protocol instances. Add protocol declarations, signatures, and type variables to
  the Tree-sitter grammar and Zed highlighting, outlines, and indentation.

- Explain protocol checking, concrete signatures, instance lowering, and diagnostic recovery
  beside their implementation. Use `where` consistently for proposed protocol and instance
  constraints in the language draft and standard-library sketch.

- Add protocol signatures and concrete instances with type-directed function and operator
  selection. Supply Int and Float arithmetic through Num, migrate numeric samples to unified
  operators, and share ordinary function-value and partial-application lowering.
- Preserve useful diagnostics around rejected protocols and instances, avoid repeated checking
  of failed nested operands, and integrate protocol members with entry-point selection and editor
  references. Share declaration recovery boundaries and add heap-ownership execution coverage.

## 2026-10-26

- Add immutable shared protocol lookups for signatures, concrete instances, member bindings,
  and lexical candidates. Resolve aliases while preserving nominal type identity, and retrieve
  current AST nodes through stable IDs. Name callable requirements `ProtocolSignature`.

- Add AST declarations for protocols, member contracts, and concrete instances. Separate
  declaration identity from optional typing and name lookup; retain type fields on bindings,
  type definitions, and aliases. Document the AST shapes pending protocol phase integration.

- Clarify the protocol design draft's shared resolution mechanism for calls, function values,
  and partial applications, and its rules for inherited instance types and operator metadata.
  Document explicit Clone operations for globals entering ownership sinks.

- Add Zed tasks for executable and library compilation, cleaning, AST and IR generation,
  and following the compiler server log. Document the task picker, keybindings, native
  restart and protocol-log actions, and consistent LLVM toolchain setup.

## 2026-10-25

- Preserve resolved type identity across heap, destruction, clone, and native-representation
  queries, including aliases and recursive structs with colliding names. Share memory-function
  selection across generation, ownership, and validation, and report missing native field
  destructors during struct-helper generation.

- End parser source spans at owned tokens, children, and closing delimiters. Exclude trailing
  comments from diagnostic highlights and editor ranges while preserving written annotations
  in expression spans and exact malformed text in recovery.

- Document diagnostic causes, local parser recovery, and semantic analysis reuse in
  [Keeping useful compiler results after an error](../docs/articles/2026-10/2026-10-25-error-recovery-and-diagnostic-causes.md).
  Explain the current behavior with Scala/MML walkthroughs, ASCII trees, and measured
  performance results with their limits.

- Reuse immutable type, diagnostic-cause, and value-availability summaries during semantic
  analysis, avoiding repeated scans of healthy bindings while retaining failure propagation.
  Resolve synthetic conditional result types before cause analysis and skip unused ownership
  attribution scans.

- Normalize grouped and bare lambda calls through the same application path, preserving
  multi-parameter and partial calls, parameter identity, and argument evaluation order.

- Share conditional parsing across full and no-`else` forms. Recover missing conditions,
  branches, and separators locally while retaining nested clauses and following syntax.

- Recover malformed local and member bindings without discarding useful body fragments,
  real parameter scopes, or independent continuations. Retain incomplete function headers
  as failed values, preserving their source diagnostics through aliases and later analysis.

- Recover missing and malformed type annotations at their surrounding syntax boundaries,
  preserving following parameters, fields, expressions, and declarations. Retain original
  parse diagnostics through semantic analysis without reporting dependent alias failures.

- Preserve malformed type syntax as `ParseTypeError` through ingest, diagnostics, and editor
  queries. Restrict declaration-definition fallbacks to their written names. Contain speculative
  parser cuts so grouped lambda applications and tuples remain valid alternatives.

- Retain original diagnostic causes through type/reference resolution, local normalization,
  and failed results. Report independent errors while hiding proven consequences in CLI/LSP
  output, preserving raw errors for the compilation gate and partial types for editor queries.
  Distinguish undefined and ambiguous type references.

- Add LLVM IR navigation for Zed with syntax highlighting, outlines, definitions, hover,
  and references. Share document-local symbol indexing with VS Code, correct parameter
  positions and comment/string reference scanning, and provide a local installer.

- Rename term parse-error nodes and diagnostics to `ParseTermError` and
  `ParseTermErrorFound`. Update developer AST output while preserving parser behavior,
  CLI/LSP diagnostics, and source spans.

- Remove freezes from native aggregate argument packing so linked literal string operations
  can fold into direct stores. Add a macOS FizzBuzz resource-timing target for all eight variants.

- Use 32-bit arithmetic for Int string conversion and buffered integer output, including
  the minimum signed value. Retain separate 64-bit formatting for explicit Int64 values.

## 2026-10-24

- Add Rust contenders for N-Queens, extended GCD and FizzBuzz. Add a separate FizzBuzz
  benchmark for ordinary and buffered C, Go, Rust and MML output. Name buffered variants
  explicitly and consolidate shared sample programs under `benchmark/`.

- Add manual native compiler verification on Linux x86-64, Linux ARM64 and Apple Silicon macOS,
  with retained diagnostics and MML benchmark reports. Support sieve input arguments and
  separate the smaller no-TCO workload from full-size measurements. Nest the nqueens safety helper.

- Emit public `@metal:tpl` functions as exported definitions with their declared signatures.
  Expand direct and generated cleanup calls inline, retain closure entries for function values,
  and preserve complete numbered template placeholders.

- Use `@metal:repr` for representation types, `@metal:ffi` for foreign bindings, and
  `@metal:tpl["..."]` for inline LLVM templates. Apply the syntax across compiler parsing
  and displays, the prelude, samples, language documentation, and VS Code, Zed, and
  Neovim integrations.

## 2026-10-23

- Preserve lexical Unit parameters and captures across function emission while omitting their
  LLVM operands and environment fields. Share parameter lowering across ordinary, local,
  closure, and tail-recursive bodies; preserve argument effects and reject missing local
  bindings instead of loading invented globals.

- Correct the language reference's partial-application and return ownership rules, string-array
  transfers, operator syntax and defaults, tuple limitations, inline hints, tail recursion,
  conditional guidance, and String layout. Document native symbol names and repair the
  compiler-design link.
- Share callable-type lookup and application validation across references, lambdas, and returned
  functions. Handle grouped, aliased, and scheme-wrapped types consistently, resolve literal
  ascriptions before checking, and preserve contextual inference and diagnostic labels.
- Retain returned callees according to lexical ownership. Accept equivalent inline and bound
  partial applications at consuming calls and constructors, preserve borrowed lifetimes and
  cleanup ownership, and report invalid consuming transfers once per source use.

## 2026-10-22

- Carry closure environment declaration IDs in lambda metadata through ownership rewriting,
  cleanup generation, and code generation. Reject conflicting or incomplete environment
  metadata and resolve destructors through their typed layout references.
- Resolve aliases to their underlying nominal declarations when selecting clone functions and
  classifying heap-owning structs, preserving restrictions on function-containing fields.
- Report recovered parser errors nested inside expressions through CLI and editor diagnostics,
  preserving their original source locations, messages, and failed code without changing the
  recovered syntax tree.
- Preserve computed and declared expression types during simplification. Share the `Callee`
  type across the compiler and simplify application heads without unchecked casts, retaining
  binding identities and recursive argument and qualifier simplification.
- Instrument MML-generated memory accesses under `-s`, including closure destructors and
  library output. Apply ASan after optimization and executable internalization, preserving
  C-runtime stack-scope checks and isolating deferred runtime bitcode in the cache.

## 2026-10-21

- Preserve source locations through generated local bindings for partial applications and
  ownership temporaries. Report field-alias move errors at the current use and retain
  source spans for inline call-once arguments in CLI and editor diagnostics.

- Preserve binding identity when a recursive local function shadows a moved outer value.
  Accept legal shadowing while retaining last-use and use-after-move diagnostics for the
  original binding.
- Accept recursive higher-order callable forwarding through direct calls, aliases, and mutual
  recursion. Preserve unknown callable sources and reject conflicting consuming contracts.
- Report indirect-call arity errors with the callee name and expected/actual counts.
  Document and verify returned-callee partial-application effect order and reusable-callee
  ownership.
- Suppress borrowed-capture diagnostics caused by an already-rejected borrowed return,
  retaining independent errors and source locations for staged callable results. Add a
  runnable diagnostic sample covering direct and scoped partial applications.

## 2026-10-20

- Add a bounds-checked MML sieve alongside the unchecked benchmark and include it in
  the sieve build and timing targets.
- Preserve tail recursion across owned-closure cleanup when destruction only releases storage.
  Retain captured storage through borrowed aliases, evaluate arguments once in source order,
  and preserve custom destructor effects and conditional ownership.
- Evaluate Unit arguments on recursive loop edges and construct String literals without
  per-iteration stack allocations. Add native lifetime and bounded-resource regressions.

## 2026-10-19

- Keep staged-call operands paired with their parameter and ownership information through
  lowering, retaining stage boundaries and destruction order. Strengthen regression coverage
  for the distinction between observed callable targets and complete lexical proofs.
- Elaborate partial applications inside lambda callees when the surrounding call supplies
  several arguments. Preserve lexical bindings, saturation, evaluation order, and local
  error recovery through shared scope-aware lambda-body traversal.
- Share typed call-stage boundaries across callable flow, capture transfers, and ownership
  analysis. Match arguments and final results to their actual invocation, reject incompatible
  consuming contracts and repeated call-once use, and preserve nullary calls and cleanup.
- Preserve borrowing through fully applied lambda-literal lowering. Keep temporary arguments
  caller-owned, retain explicit moves, and destroy each retained allocation exactly once.
- Document union declarations with type parameters, single-value wrappers, and named
  fields. Specify variant-set subtyping, narrowing, and exhaustiveness in the union spec.
- Add MinnieML support for Zed with syntax highlighting, bracket matching, outlines,
  indentation, and `mmlc lsp` integration for diagnostics, hover, definitions, references,
  workspace symbols, and semantic highlighting. Provide a shell installer that builds
  the grammar and language-server adapter from local sources, with configurable compiler
  paths and documented semantic-highlighting setup.

## 2026-10-18

- Accept immediate calls of zero-parameter lambda literals with Unit arguments. Evaluate the
  argument before the body in the enclosing scope, preserving side effects and conditional
  control flow without constructing a closure. Restore the preserved regression and reject
  non-Unit arguments with the ordinary type-mismatch diagnostic.

## 2026-10-10

- Preserve mixed ownership through local and scoped bindings, consuming calls, owning fields,
  returns, and move captures. Carry saved ownership witnesses across scopes and clean up each
  retained allocation on its applicable path. Move owned outcomes and clone only permitted
  static outcomes at owning boundaries, including closure creation. Preserve borrowing rules,
  partial-application clone restrictions, evaluation order, and existing value and closure ABIs.
- Remove the hardcoded macOS 15 deployment default. Let Clang select the local macOS
  deployment version, including builds with cached local targets, and preserve explicit
  `--target` values. Keep portable CPU defaults and the `--cpu native` override.
- Add keyboard playback controls to the animated A* sample: Space pauses or resumes,
  and Up/Down change the playback rate by 1 FPS per press, with a minimum of 1.
  Keep input responsive while paused and show playback speed, state, and controls.
- Use the target CPU baseline by default and retain `--cpu native` for host optimization.
  Default local and unversioned macOS ARM64 targets to macOS 15.0, preserve explicit OS
  versions and target environment components, and reject cross-architecture native CPU
  selection. Apply matching CPU and deployment settings to generated code and the runtime.
- Compile MML benchmarks with `--cpu native`, including optimization/TCO comparison variants.

## 2026-10-07

- Preserve branch-local borrow dependencies through conditional merges. Reject nested field
  aliases that outlive their temporary owners, while accepting borrows within live-owner scopes
  and retaining use-after-move diagnostics across aliases.
- Resolve calls and operators inside field qualifiers, including recovery, forward dependencies,
  and closure captures. Retain temporary record owners through field use and callable-field
  invocation, preserve argument-before-callee evaluation, and reject covered borrowed-field
  escapes.

## 2026-10-06

- Preserve expression exit blocks through call arguments, evaluated callees, and operators,
  including conditional Unit arguments. Keep enclosing conditional PHIs and recursive loop
  back edges valid, and restore the animated A* sample's inline conditional array argument.
- Fix mixed string returns through nested conditionals and local scopes. Clone static result
  paths before cleanup while preserving owned results, borrowed-return rejection, and evaluation
  order. Restore ordinary caption calls in the animated A* sample.
- Add runtime `ar_int_fill` to fill an entire borrowed integer array, including empty arrays.
  Initialize the console A* wall map before placing obstacles.
- Fix forward references to global integer, Boolean, string, and float literals by resolving
  cached binding and expression types. Preserve explicit Int/Int32 annotations and allow
  literals to be declared before or after their uses. Replace the animated A* sample's
  constant-returning functions and integer constant records with plain global bindings.
- Add `astar3_animated.mml`, which records A* decisions and animates them with raylib.
  Show neighbor rejection reasons, search costs, and the final path; retain wall arguments
  and add an optional speed argument defaulting to 30 events per second. Keep the final
  display open until the user closes the window.
- Preserve proven function entries through partial application for capturing and non-capturing
  targets. Call known entries directly with their actual environments, omit redundant callable
  payloads, and retain indirect calls when value flow cannot prove one target. Keep argument
  effects, ownership, and the public closure representation intact; restore the original
  partial-application regression and document the analysis and environment layout.

## 2026-10-05

- Call non-capturing local functions directly without a closure environment argument.
  Follow local aliases by binding identity and share one closure adapter when the same
  function is also passed or returned as a value. Preserve recursion, argument effects,
  and ownership behavior; restore the direct-only local-lambda regression.
- Preserve failed tool diagnostics in compiler errors without printing duplicate failures.
  Keep expected exit codes and runtime panic output quiet in passing tests.
- Add a standalone MML/C aggregate sample with two- and four-float structures and a
  24-byte integer structure passed and returned by value. Include commands to generate
  optimized IR for comparison and build the executable in `build/target`.

## 2026-10-04

- Add module `@link` directives with ordered native-library inputs and per-entry warnings
  for object builds. Share target layouts and generic aggregate C ABI lowering across
  native calls, returns, callable adapters, and destructors on x86-64 and AArch64.
  Add owned CString conversion and zlib/raylib examples.
- Make `Int` a signed 32-bit type, including runtime lengths, indexes, and IntArray data.
  Preserve pointer and allocation widths and explicit Int64 support. Check literal and
  parsing boundaries, refresh runtime caches by source content, and use bounded inputs
  across matching benchmark implementations.
- Record the ABI-only and Int32 benchmark datasets and
  [historical comparison report](../benchmark/results/report-2026-10-04-aarch.md), including
  checked-access costs and the two-stage improvement in default optimized matrix loops.

- Document the module-level `@link` design: ordered library names with default, static,
  and shared selection; static partial linking for `.o` output; and an error for explicit
  shared inputs in object builds. Include the compiler-state integration and consolidation
  of timed and untimed native compilation entry points in the implementation plan.

## 2026-09-30

- Define `Unique` and `Clone` as fundamental protocols in the future memory design,
  with the consuming `drop` operation supplied by `Unique`. Describe user implementations,
  aggregate derivation, and compiler-enforced rules. Mark the companion notes as consumable
  input to the design documents and align their Markdown tables.

## 2026-09-28

- Construct callable values with reusable null-environment adapters instead of loading from
  function symbols. Share native ABI and template call lowering, preserve literal closure
  operands in global initialization, and restore the nullary function-value regression.

## 2026-09-27

- Document callee-traversal failures in PAP elaboration and capture-transfer analysis,
  with reproducers and phase-level repair criteria. Define the Simplifier callee-type
  correction and closure environment identity-validation requirements.

- Document built-in pipe rewriting with first-argument insertion, stage grouping,
  token reservation, source diagnostics, and composition with placeholder expressions.

## 2026-09-25

- Add `-P` / `--parser-metrics` for parser counters and per-rule timings.
  Keep `-m` / `--metrics` for compilation timings and stage totals. Both flags
  work independently or together for compilation, `run`, `ast`, and `ir`.

- Add struct-field mutation and array-element replacement probes. Document the array
  setter's leaked original string and the unresolved borrow-invalidation contract.

- Define `design` and `needs_work` task states and include them in the task template.

- Document the expression-normalization diagnostic cascade with a standalone reproducer
  and define recovery requirements for preserving valid structure across semantic failures.

- Refine the intrinsic-array draft with owned elements, scope-dependent storage,
  intrinsic AST nodes, indexing, replacement cleanup, and element-dependent cloning.
  Describe mutation effects and a proposed array-wide borrow-invalidation rule;
  keep invalidation policy and resource initialization open.

## 2026-09-24

- Restore six materialization regressions with emitted-IR assertions for direct calls and
  null-environment function values, preserving their source programs.

- Restore the borrowed-PAP return-escape regression with a typed ownership diagnostic assertion.

## 2026-09-23

- Clarify the combined type, mode, and effect contracts in the renamed
  [design discussion](../docs/brainstorming/mem/types-modes-effects-discussion.md).
  Consolidate sequential borrowing rules, define candidate `noalias` as one live
  reference, and state how borrowed closures inherit their owners' lifetime bounds.

- Enforce the single-term expression contract during ownership analysis. Preserve malformed
  argument syntax and independent diagnostics without inventing ownership, clones, or cleanup.
  Traverse qualifier expressions once and keep call-boundary lifetime checks observational.
  Cover recovery syntax and exactly-once argument statement effects.

- Restore regression coverage for alias-typed local cleanup, scalar-return ownership,
  consuming-call use-after-move, and lambda-parameter shadowing in loopified code.

## 2026-09-20

- Preserve ownership-analysis temporary-name counters through conditional branches and nested
  lambda bodies. Keep generated condition and argument-temporary names distinct across branches,
  bodies, and subsequent arguments while retaining ownership-scope isolation. Add regressions
  for generated-name and binding-ID uniqueness.

## 2026-09-17

- Add bounds-checked quicksort benchmarks in MML and C, with matching deterministic
  inputs and median checksums. Include both variants in build and timing targets;
  the C generator uses defined 64-bit wrapping arithmetic.

- Outline a candidate `noalias` mode in the modal memory notes, distinguishing absence
  of aliases from exclusive borrowing through loops, recursion, and callbacks.

- Separate `Unique` ownership, `Drop` cleanup, and `Clone` duplication in the memory
  evolution proposal and modal design notes. Distinguish integer-backed permission tokens
  from file handles, and update aggregate derivation and cleanup examples.

- Continue PAP and closure elaboration through independent type errors. Track unavailable
  values through aliases to prevent false ownership diagnostics while preserving genuine
  use-after-move errors and editor highlighting inside failed expressions.

- Add modal memory design notes connecting MML's ownership and PAP contracts to OxCaml's
  modes. Outline refinements to memory evolution, async borrowing restrictions, and shared
  handle ownership, with source references and commented syntax proposals.

## 2026-09-16

- Compile nested capturing recursion to valid LLVM loops while preserving local binding
  identity and ordinary recursive calls. Reuse borrowed closure storage with refreshed
  captures and allow synchronous higher-order borrows. Cover nested loops, mixed recursion,
  and closure lifetimes with codegen regressions, a smoke sample, and sanitizer checks.

- Add a sequential source-compiler smoke harness and nested matrix benchmarks in i-j-k
  and i-k-j order. Use `-O3` as the benchmark default on all platforms and allow measured
  run counts to be overridden with `BENCH_RUNS`.

- Add checked-array matrix multiplication benchmarks with nested loop helpers in i-j-k
  and i-k-j order. Include both in build and timing targets, and record their overhead
  against unchecked MML and their performance against Go in the
  [checked matrix benchmark report](../benchmark/results/2026-09-16-safe/Readme.md).

## 2026-09-15

- Add a matrix multiplication variant with nested, capturing loop helpers as a reproducer
  for invalid LLVM emission with TCO enabled. Exclude it from benchmark build and timing
  targets until the compiler defect is fixed.

## 2026-09-14

- Expand owning-PAP coverage across direct and local returns, local allocation, and PAP
  creation inside returned lambdas. Check call-once behavior through aliases and higher-order
  calls, borrowed-input rejection, and cleanup of uncalled lambdas and unused returned PAPs.
  Extend the sample with a local-return example and its borrowed-parameter counterexample.

- Allow move lambdas to consume owned PAP captures directly, move them into locals, or
  return them. Preserve call-once contracts for owning PAPs returned by ordinary functions
  and move lambdas, and clean up captured values exactly once when invoked or dropped.
  Keep closures that only borrow their captures and noncapturing function aliases reusable.
  Add passing and rejected samples, semantic regressions, and native sanitizer coverage.

## 2026-09-13

- Add the September Apple M5 benchmark report and full results for 58 configurations.
  Compare four earlier rounds, trace relevant codegen and build-flag changes, and include
  standalone memory, instruction, and cycle measurements with their source logs.

- Attach matching field TBAA tags to closure capture loads and stores. Describe known
  capture-environment storage with LLVM alignment and dereferenceable attributes for
  regular and tail-recursive entries, while keeping null and unknown-layout environments
  free of storage promises.

- Add a Go matrix benchmark using i-k-j order and row slices to eliminate inner-loop
  bounds checks. Include it alongside the existing variants in timing and memory runs,
  and correct the original BCE variant's comment. Keep the restricted C variant in
  i-j-k order to isolate the effect of `restrict` from loop interchange.

- Add Java JVM and GraalVM native-image benchmarks for quicksort, sieve, and matrix
  multiplication, plus Python quicksort. Include Python in drag races only with `BENCH_SLOW=1`.

- Select optimization with mutually exclusive `-O0`, `-O1`, `-O2`, and `-O3` flags.
  Forward repeatable `--llvm-opt-arg` values to LLVM `opt`, preserving argument boundaries.

- Keep passing tests and local compiler publication quiet while retaining failure diagnostics.

- Probe Clang for target CPU and feature attributes and apply them consistently to emitted
  functions and global initializers. Cache probes by Clang identity and target flags, and
  separate runtime caches across toolchain configurations.

- Initialize the interchanged matrix benchmark's output before accumulation and compile its
  drag-race variant with `-force-vector-interleave=4`.

- Document operator definitions as lambda bindings and operator uses as application chains,
  including stable reference IDs and candidate selection. Set postfix factorial below prefix
  signs in the expression-rewriting examples and the tail-recursive factorial sample.

- Show the `~` prefix on consuming parameters in Lambda AST output.

## 2026-09-12

- Preserve AST nodes in ownership analysis, conditional code generation, tail-recursion
  helpers, and struct-field lookup. Keep application nodes through argument analysis and
  use node copies for rewrites to retain metadata and evaluation order.

- Share local binding and cleanup construction across ownership analysis, PAP elaboration,
  direct-lambda lowering, and closure invocation. Preserve wrapper function types, binding
  identities, consuming contracts, and continuation source locations and annotations.

- Require a compact execution checklist in task documents and the template, showing completed,
  active, and pending steps in delivery order. Keep detailed plans and historical evidence
  separate from the current overview; expand only the active subitem and its next action.

- Centralize readable binding identities with immutable allocation history across semantic
  rewrites. Preserve reference targets while refreshing indexes to current definitions; assign
  identities to generated helper parameters and reject duplicate parameters in nested lambdas.

- Require task recommendations to show the full path from the memory entry through the task
  file to the selected entry, with verified clickable locations and selection rationale.
- Require self-contained tracking documentation with concise status and approval fields,
  current working memory, and no conversation or administrative narration. Apply the same
  requirements to the task template and tracking review checklist.
- Define paragraph-style spacing for Scala and code review, with compact simple case sequences
  permitted when they remain easy to read.
- Preserve generated-local counters through scoped call arguments so subsequent arguments
  receive distinct temporary and condition names. Name direct lambda-application analysis
  explicitly in the ownership pass.

## 2026-09-11

- Support nested consuming-PAP calls by analyzing arguments once in source order, preserving
  ownership moves and temporary cleanup. Reject later uses and argument borrows invalidated
  by those moves; destroy borrowed inline move-closure temporaries after their call.
- Add a commented nested-call sample and regressions for consumption, closure cleanup, and
  argument evaluation order.
- Preserve branch ownership for conditional arguments: free only owned results, transfer
  consuming branches individually, and reject borrowed sources. Ordinary calls, inline calls,
  and let bindings share condition decisions so effectful predicates run once.

## 2026-09-10

- Allow consuming arguments to be supplied after partial application, preserving ownership
  through aliases, returns, higher-order calls, and staged application. PAPs that retain
  their captures accept fresh consuming arguments repeatedly; transferred payloads remain
  call-once.
- Evaluate partial-application arguments once at creation, in source order. Track borrowed
  payload lifetimes and explicit ownership transfers through aliases and higher-order calls;
  release owned payloads exactly once when dropped or forwarded by a consuming call.
- Document PAP ownership rules and implementation limitations, with a commented sample
  contrasting reusable owning closures, borrowing PAPs, and consuming PAPs.
- Clarify review recovery after automated interruptions, preserving confirmed findings and
  distinguishing incomplete coverage from a completed review.
- Clarify semicolon termination, expression sequencing, and local binding scope in the
  language reference; illustrate attached and standalone terminator placement in the style guide.
- Port the local collaboration workflow from y0y: use task files and selected working memory,
  retain useful designs with their tasks, and preserve older plans and tracking in history.
- Remove the GitHub helper scripts and the retired tracking/specs layout.
- Define `finish task` (also `complete task`) to verify, log, mark complete, and commit;
  `finish errand` verifies, logs, and commits untracked work. Push only when requested.

## History imported on 2026-09-10

The entries below preserve the former tracker's change log verbatim. They include claims
from earlier branches, including the abandoned lambda implementation; they do not establish
completion on `dev-lambda-unify`. For that branch's evidence, use the
[lambda task](tasks/completed/unify-lambdas.md) and [migration handoff](tasks/completed/unify-lambdas.md#migration-handoff).
Historical paths and issue references describe their original context.

- 2026-06-18: #255 unify-lambdas — accept nullary lambda heads in immediate application
  - `TypeChecker.scala`: immediately-applied nullary lambdas now use the lambda application path,
    check the explicit `Unit` argument, and compute a `Unit -> T` function type for the lambda.
  - `MaterializationAnalyzerTests.scala`: un-ignored the nullary immediate-application regression
    so arity-0 direct-call materialization remains pinned.

- 2026-06-07: #255 unify-lambdas S8.6.1b — PAP ownership without implicit cloning
  - `OwnershipAnalyzer.scala` / `ExpressionRewriter.scala`: PAPs and lambda values now carry
    struct-like env ownership metadata. Borrowed heap payloads reject escaping returns, while
    already-applied consuming heap arguments move into the generated PAP env.
  - `Applications.scala` and Direct-call metadata: Direct PAP creation now stores borrowed or
    moved operands directly, with no hidden heap clone calls. PAP env destructors free only owned
    fields, and full application of owned payloads switches later cleanup to raw-env-only.
  - Error printers and tests: added the borrowed-PAP escape diagnostic and regressions for
    escaping/non-escaping borrowed PAPs, moved heap payloads, no implicit clones, and owned-field
    destructor behavior.
  - Docs/specs/mem programs: removed the temporary PAP implementation note from
    `docs/memory-model.md`, updated the PAP ownership spec/plan, and rewrote Direct PAP mem
    samples to use explicit `~` ownership transfer instead of clone-based ownership.
  - `context/dev-tools.md` / `context/coding-rules.md`: documented that `sbtn` commands must not
    be run in parallel; batch tasks into one `sbtn` invocation or run them sequentially.

- 2026-06-02: #255 unify-lambdas S8.6.1a/S8.6.1b — Direct PAP heap-payload ownership
  - S8.6.1a identified the escaping Direct PAP heap-payload bug, but the clone-per-PAP
    implementation direction is rejected because PAP creation must not insert hidden heap clones.
  - `context/specs/pap-ownership-model.md`: added the accepted PAP ownership model: borrowed heap
    PAP payloads may not escape their owner scope; moved heap PAP payloads require explicit `~`
    ownership transfer; partial application with remaining consuming parameters stays rejected.
  - `context/specs/unify-lambdas-plan.md` / `context/tracking.md`: added S8.6.1b as the next bug
    subtask to replace clone-per-PAP with explicit borrowed-vs-owned PAP payload rules.

- 2026-05-31: #255 unify-lambdas S8.6.1 — free Direct move-lambda owned-heap captures
  - `ExpressionCompiler.scala` / `codegen/emitter/package.scala`: `evaluateDirectCaptures`
    returns `DirectCaptureCleanup`s for the owned heap captures of a move Direct lambda; new
    `emitDirectCaptureFrees` emits one `__free_<T>` per capture at the binder's scope exit,
    gated on `isNativeMemFn` so module-defined struct destructors are not re-declared.
  - `FunctionEmitter.scala`: extracted `isNativeMemFn` from `resolveMemFnLlvmName`; threaded
    capture cleanups through `compileBoundStatements` / `compileDirectBoundStatement` and
    `compileTailRecBody` so loopified paths free per iteration before the back-edge.
  - `expression/Applications.scala`: the sequence-let Direct binder frees its owned heap
    captures after the body.
  - `ClosureCodegenTest.scala`: IR coverage for literal, owned-String, owned-struct, and
    loopified Direct captures.
  - `tests/mem/direct-move-literal-capture.mml` / `direct-move-owned-string-capture.mml` /
    `direct-move-owned-struct-capture.mml`: pinned ASan+LSan regressions.
  - `context/specs/unify-lambdas-plan.md`: recorded S8.6.1 and S8.6.1a — the escaping
    Direct partial-application heap-capture use-after-free this fix exposes, open and to be
    resolved before the S8.6 correctness item is closed.

- 2026-05-31: #255 unify-lambdas S8.5b — Direct partial-application env TBAA parity
  - `Applications.scala` / `ExpressionCompiler.scala` / `FunctionEmitter.scala`:
    Direct callable capture operands now carry semantic TBAA type names through nested
    Direct captures, Direct-call lowering, and Direct partial-application generation.
  - `Applications.scala`: Direct partial-application env stores and PAP-entry env loads
    carry field-specific `!tbaa` metadata, including the destructor slot and payload
    fields for applied args and captured operands.
  - `TailRecursionLoopificationTest.scala`: pinned escaped and captured Direct PAP env
    layouts, TBAA offsets, and load/store tags.

- 2026-05-31: QA follow-up — expression-oriented Direct lambda guard
  - `ExpressionCompiler.scala`: rewrote the Direct-lambda value-position guard in
    `compileLambdaLiteral` without an early `return`.

- 2026-05-31: #255 unify-lambdas S8.5a — Direct partial-application env lifetime/drop hardening
  - `Applications.scala` / `OwnershipAnalyzer.scala` / `ClosureMemoryFnGenerator.scala`:
    generated Direct partial-application closures now use heap envs with destructor slot
    0 when they become first-class function values, and returned function values are
    dropped through `__free_closure`.
  - `ExpressionCompiler.scala` / `FunctionEmitter.scala`: Direct callable scope entries
    carry enough signature information for undersaturated Direct calls while preserving
    saturated Direct calls that return function values.
  - `TailRecursionLoopificationTest.scala` / `tests/mem/escaping-paps.mml`: pinned the
    PAP env layout, capture offset, destructor dispatch, and ASan/LSan escaping-PAP
    regression.
  - `mml/samples/partial-fac1.mml` / `context/coding-rules.md`: kept the original
    local tail-recursive partial-application sample in the mandatory smoke list.

- 2026-05-31: #255 unify-lambdas follow-up planning — Direct partial-application env hardening
  - `context/specs/unify-lambdas-plan.md` / `context/tracking.md`: added S8.5 to
    harden Direct partial-application closure envs before S9. The next slice should
    prove escaping partial-application closures do not dangle, stop treating every
    generated partial-application env as stack-local, and add TBAA metadata parity
    for generated partial-application env load/store fields.

- 2026-05-31: #255 unify-lambdas S8 — direct loopification for tail-recursive lambdas
  - `ExpressionCompiler.scala` / `Applications.scala`: Direct tail-recursive scoped
    bindings stay on the Direct lowering path; `compileLambdaLiteral` now rejects every
    Direct lambda that reaches value-position lowering.
  - `FunctionEmitter.scala`: loopified plain-direct entries can carry Direct trailing
    captures as stable entry parameters while user parameters remain loop PHIs.
  - `ClosureMemoryFnGenerator.scala`: closure env structs are synthesized only for
    lambdas whose allocation classifier reports a real env.
  - `TailRecursionLoopificationTest.scala` / `FunctionSignatureTest.scala` /
    `TbaaEmissionTest.scala`: refreshed assertions for Direct loopified capture params
    and retained materialized-env coverage on non-Direct closure paths.

- 2026-05-31: #255 unify-lambdas S7/S7.5 — centralize closure env allocation classification
  - `ast/terms.scala`: added `ClosureEnvAllocation` and `Lambda.closureEnvAllocation` as
    the model-level derivation for no-env, stack borrow-env, and heap move-env shapes.
  - `ExpressionCompiler.scala` / `FunctionEmitter.scala` / `ClosureMemoryFnGenerator.scala`:
    routed call-site env allocation, capture field offsets, destructor-field layout, and
    env free generation through the shared classifier while preserving the tail-recursive
    Direct wrapper carve-out until S8.
  - `ClosureCodegenTest.scala` / `TbaaEmissionTest.scala`: pinned materialized borrow-env
    stack layout, materialized move-env heap/dtor layout, and move-env TBAA offsets.
  - `context/specs/unify-lambdas-plan.md`: recorded the S7.5/S7.6 outcome and left
    stack-promotion as S11 with ownership metadata as the future input.

- 2026-05-31: #255 unify-lambdas S4/S5 — close ownership classification and return-escape cleanup
  - `OwnershipAnalyzer.scala`: collapsed return-position borrowed-ref and borrow-closure
    discovery into a single tagged `ReturnEscape` walker while preserving closure-specific
    diagnostics as renderings of generic ownership checks.
  - `OwnershipAnalyzerTests.scala`: added consuming higher-order parameter regressions for
    top-level and inline non-capturing function values, keeping caller-side closure cleanup
    suppressed while callee-side consuming cleanup remains universal.
  - `context/specs/unify-lambdas-plan.md` / `tests/mem/direct-move-closure.mml`: marked
    S4/S5/S6 status current and replaced stale direct-move-closure failure notes with the
    passing direct-lowering behavior.

- 2026-05-31: #255 unify-lambdas S6.5 — deduplicate named-function closure thunks
  - `ExpressionCompiler.scala` / `codegen/emitter/package.scala`: added a named closure-entry cache so repeated first-class uses of the same named function reuse `@<fn>__closure_entry` instead of fresh anonymous forwarding thunks.
  - `FunctionSignatureTest.scala`: pinned stable named-function closure entries and added repeated higher-order named-function coverage.
  - `TailRecursionLoopificationTest.scala`: refreshed the tail-recursive named-function value assertion to the stable closure-entry shape.

- 2026-05-31: #255 unify-lambdas S6 Phase 6.4 — complete closure codegen cleanup
  - `ClosureCodegenTest.scala`: un-ignored the local move-capturing closure cleanup regression that pins direct calls to the generated env destructor.
  - `codegen/emitter/expression/package.scala` / `ExpressionCompiler.scala`: replaced the misleading `isDirectCallableRef` helper with `resolvesToNamedFunctionSymbol`, making the direct-call fallback explicitly about emitted named-function symbols.
  - `FunctionSignatureTest.scala`: added mixed direct and higher-order top-level function coverage so each use site keeps the correct call representation.

- 2026-05-30: #255 unify-lambdas — fix zero-field closure-env TBAA emission
  - `codegen/emitter/package.scala`: zero-field TBAA struct layouts now skip metadata emission; non-empty struct metadata is built from operand lists to avoid dangling separators.
  - `TbaaEmissionTest.scala`: added `lambda-factorial`-shaped regression coverage for zero-field closure-env TBAA suppression.
  - `context/coding-rules.md`: added `mml/samples/lambda-factorial.mml` to the mandatory post-task smoke checks.

- 2026-05-25: #255 unify-lambdas S6 Phase 6.3.d — completed Direct callable capture boundary
  - `FunctionEmitter.scala`: tail-recursive bound statements now lower let-bound Direct lambdas as `DirectCallable` entries instead of sending them through value-position closure materialization.
  - `ClosureCodegenTest.scala` / `FunctionSignatureTest.scala`: refreshed stale Direct ABI IR assertions and kept materialized-env coverage on deliberately non-Direct function-value paths.
  - Verification: full `sbtn test` passes after scalafmt/scalafix.

- 2026-05-24: #255 unify-lambdas S6 Phase 6.3.d — fix Direct callable capture boundary
  - `LoweredCaptureLayout.scala`: added `LambdaBindingIndex` plus a lowered capture-layout helper that expands captured Direct callables into the value operands their entries need.
  - `ClosureMemoryFnGenerator.scala`: synthesized closure env structs from lowered capture slots instead of raw `lambda.captures`, so env fields match the runtime representation generated by codegen.
  - `ExpressionCompiler.scala` / `FunctionEmitter.scala`: shared the lowered capture layout between Direct trailing params and materialized closure env setup/load; closure bodies now rebuild captured Direct sibling entries from loaded operands rather than treating them as first-class `{ ptr, ptr }` values.
  - `FunctionSignatureTest.scala`: added a regression for a materialized local helper that captures a Direct sibling helper, asserting the env stores the sibling's operands and calls the Direct entry.
  - `TbaaEmissionTest.scala`: re-aimed the captured-function TBAA fixture at a deliberately non-Direct function value so it still exercises real fat-pointer env fields under Direct lowering.

- 2026-05-24: #255 unify-lambdas S6 Phase 6.3 — make universal closure free optimizer-visible
  - `FunctionEmitter.scala`: generated universal closure destructors now use a dedicated LLVM attribute group.
  - `Module.scala`: emits that group as `alwaysinline`, keeping the generated `__free_closure` as the semantic cleanup backstop while exposing its null-env guard and destructor dispatch to LLVM.
  - `mml/samples/closure-free-shapes.mml`: added a retained sample covering both a non-capturing function value and a move-capturing closure with runtime input, so optimized cleanup shapes can be inspected without constant-folding the whole program.
  - Plan updated: the source-aware consuming-param elision idea is dropped for this slice because a generic consuming `TypeFn` param cannot see call-site lambda materialization without specialization or caller-side cleanup emission. Phase 6.3 is now the inline-for-optimizer request; remaining S6 work is Phase 6.4's IR-shape refresh.

- 2026-05-20: #255 unify-lambdas S6 Phase 6.2.c — keep `CapturedLiteral` captures in the Direct call shape
  - `ExpressionCompiler.scala`: `DirectTrailingSlot.Value` gains `cloneFnId: Option[String]`. `computeDirectTrailing` now treats `Capture.CapturedLiteral` as a value-shaped slot carrying the clone fn id; the slot's `outerOperand` falls back to `@<name>` when the capture isn't in the enclosing function scope (top-level binding case).
  - `evaluateDirectCaptures` returns `(CodeGenState, List[(op, ty)])`: for each clone-bearing slot it emits an ABI-lowered `__clone_<T>` call at the binder site and threads the cloned operand as the trailing argument. `Applications.compileBoundLambdaArg` Direct case threads the post-clone state into the body compile call.
  - Factored the clone-call shape into `emitCaptureCloneCall`; the env-materialization path (`emitCallSiteEnv`) now delegates to the same helper instead of inlining the ABI-lowered call.
  - Closes the P1b Codex finding: a Direct move lambda capturing a string literal no longer references an undefined outer SSA register; the cloned value flows through the lambda's own trailing param. End-to-end smoke (`let msg = "hello"; let greet = ~{ println msg; }; greet ();`) compiles and prints `hello`.
  - `FunctionSignatureTest`: new regression `Direct move lambda capturing a heap literal clones at the binder site` asserts (1) `main` emits `__clone_String`, (2) `greet`'s signature carries `%struct.String`, (3) `greet`'s body consumes its own trailing param.
  - Full mem harness 23/23. Smoke samples hola/quicksort/astar2 green. Test count 425 → 426; same 9 pre-existing Phase 6.4 stale-IR failures.
  - **Known open issue (deferred):** the cloned heap value passed to a Direct move lambda has no free site emitted at the call frame; for `String` captures this is a leak. Pinned for follow-up under S6.x / S11 once the Direct-move ownership model is decided. Not exercised by the existing mem harness fixtures.

- 2026-05-20: #255 unify-lambdas S6 Phase 6.2.b — thread direct-callable captures through nested Direct lambdas
  - `ExpressionCompiler.scala`: replaced `valueShapedCaptures` with `computeDirectTrailing` — for each `CapturedRef` whose enclosing-scope entry is a `DirectCallable`, expand the callable's `captureOperands` into fresh trailing slots and rebind the inner `DirectCallable` to point at the new inner-slot registers. `compileDirectLambda` and `evaluateDirectCaptures` both consume the unified trailing layout, keeping the call-site outer-operand order aligned with the inner LLVM signature.
  - Closes the P1a Codex finding: nested case `outer(a) { let f = { x -> x + a }; let g = { y -> f y }; g 1 }` no longer reuses g's `%0` (= `y`) as `f`'s captured `a` operand; `a` is threaded as a fresh trailing param of `g`.
  - `FunctionSignatureTest`: new regression `nested Direct lambda threads outer Direct callable's captures` asserts (1) `g`'s signature is `(i64 %0, i64 %1)`, (2) `g` calls `f` with `(%0, %1)` not `(%0, %0)`, (3) `outer` passes its own `%0` as `g`'s trailing arg.
  - Full mem harness 23/23. Test count rises 424 → 425; same 9 pre-existing stale-IR failures (Phase 6.4 work).

- 2026-05-20: #255 unify-lambdas S6 Phase 6.2 — Direct lowering: no env, no wrapper, no malloc
  - `ast/terms.scala`: `Materialization` enum (`Direct | NullEnv | Materialized`) + `Lambda.materialization` helper derived from `(meta.isDirect, captures.isEmpty)`. Single source of truth for lowering shape.
  - `codegen/emitter/package.scala`: `ScopeEntry` extended with `directCallable: Option[DirectCallable]`. `DirectCallable(entryName, captureOperands)` records the entry symbol + ordered trailing-arg operands.
  - `ExpressionCompiler.scala`: new `compileDirectLambda` emits one deferred LLVM fn with signature `(userParams..., captureTypes...)` — no env ptr, no closure-entry wrapper. Recursive self-references resolve through a self-DirectCallable injected into the body scope; `valueShapedCaptures` filters out direct-callable captures (propagated via inherited scope) and `Capture.CapturedLiteral` (top-level fn refs, resolved via global symbol). `compileLambdaLiteral` errors on non-tail-rec Direct lambdas (analyzer/codegen disagreement is a bug, not a fallback).
  - `Applications.scala`: `compileBoundLambdaArg` dispatches on `Materialization` — Direct uses `compileDirectLambda` + DirectCallable scope entry; NullEnv and Materialized keep the wrapper-based path. `compileApp` consults `ScopeEntry.directCallable` before any indirect-call decision and routes through new `compileDirectCall` (`call @entry(args..., captureOps...)`).
  - `ClosureMemoryFnGenerator.scala`: `collectCapturingLambdas` gated on `materialization == Materialized` — Direct lambdas never get env structs synthesized.
  - `docs/design/compiler-design.md`: documented the closure-materialization runtime null-guard as the closure analog of the `__owns_*` heap-conditional-join witness. Logged the open design question of replacing the runtime backstop with stricter static reasoning.
  - **Pinned regression `tests/mem/direct-move-closure.mml` passes under ASan+LSan**: the S4→S6 carry-over leak is closed. Full mem harness 23/23. 216 semantic tests + tail-rec tests + 3 smoke samples (hola/quicksort/astar2) all green.
  - **Tail-rec carve-out (deferred to S8)**: tail-recursive Direct lambdas (e.g. `factorial_tco`) continue to flow through the wrapper-based lowering. S8 ("Tail-recursion follow-up under unified model") already targets "immediate-application tail-recursive lambdas validated against the unified pipeline" — Direct + loopification lands there.
  - **IR-shape test refresh deferred to Phase 6.4**: `ClosureCodegenTest` (8), `FunctionSignatureTest` (1), `TbaaEmissionTest` (1) — assertions are stale w.r.t. the new Direct lowering. No functional regression; surfaced as expected drift.
  - Plan: marked S6 in progress with the Phase 6.2 landed-scope delta + carve-out + remaining work (Phases 6.3 / 6.4).

- 2026-05-20: #255 unify-lambdas S5 — unify return-escape walkers; close admin-wrapper aliasing hole
  - `OwnershipAnalyzer.scala`: collapsed the two return-escape walkers
    (`returnedBorrowedRefs`, `returnedBorrowClosures`) at the call site through a single
    `ReturnEscape` sum. `RefEscape` dispatches to `BorrowEscapeViaReturn` (gated on owned
    return type); `LambdaEscape` to `BorrowClosureEscapeViaReturn` (unconditional). The
    `escapeErrors` flatMap in `analyzeLambda` replaces the prior two-list concatenation.
  - Tightened `returnedBorrowedRefs` with administrative-`App`-wrapper descent (the same
    shape the closure walker already had). Tightened `returnsBindingParam` with admin-
    wrapper descent, closing a preexisting analyzer hole both walkers shared at depth
    ≥ 2: patterns like `let x = s; let y = x; y` (and the lambda-shaped analog) now
    raise the correct escape diagnostic. No existing fixture exercised this shape, so
    no behavior change on the test corpus.
  - Shadowing-safe descent: when descending into a wrapper body, the wrapper's own
    params are masked from the descent scope so the body's Ref-by-name lookups can't
    accidentally hit a shadowed outer binding. The body-returns-ours arm of
    `returnsBindingParam` is gated on the wrapper not shadowing OUR param's name, so
    the name-equality leaf check can't misread the wrapper's own param as a Ref to
    ours. Codex P2 — `let s = "static"; s` inside `fn f(s: String): String` no longer
    false-positives.
  - `OwnershipAnalyzerTests.scala`: 5 new regression guards — single-level let-wrap +
    Ref escape, let + Cond return + Ref escape, two-level nested let + Ref escape,
    two-level nested let + Lambda escape, and a negative gate (let body returning a
    static value is accepted).
  - Capture-ownership block (`analyzeLambda`) verified by inspection to already gate on
    `isOwnedValueType`; no code change. `CapturedMovedHeapBinding` and
    `CapturedBorrowedHeapBinding` remain specialized renderings of the generic
    capture-time ownership check.
  - Phase A of the original S5 plan (source-aware consuming-TypeFn-param body-end free)
    deferred to S6: the callee cannot statically know the caller's binding-source
    `freeFn`, and closing the gap cleanly requires either caller-side cleanup emission
    or a scope-info propagation that breaks `tests/mem/consume-closure.mml` if landed
    in isolation. S6's codegen rework is the natural home.
  - Plan: marked S5 in progress with a landed-scope delta paragraph and the S4→S6
    carry-over for the consuming-param free.

- 2026-05-20: #255 unify-lambdas S4 — heap-only `isOwnedType`; lambda-value ownership predicate
  - `OwnershipAnalyzer.scala`: `isOwnedType` is heap-only (`TypeFn` removed from the
    type-identity arm). Introduced `isOwnedLambdaValue(lambda)`
    = `!meta.isDirect && captures.nonEmpty && isMove` and used it at the lambda-arm
    classifiers (`termReturnsOwned`, `lambdaAllocates`). Introduced
    `isOwnedValueType` (heap OR `TypeFn`) and used it at every site that propagates an
    already-classified function value (return-ownership discovery, allocation propagation,
    owned-binding scope frees including the consuming-param body-end free, conditional
    cross-branch frees, capture classification, borrow-escape-return check, and final
    cleanup). Net observable behavior change at the analyzer: a direct move-capturing
    binding (`isDirect = true`) no longer registers an owned env via `lambdaAllocates` —
    this is the documented S6 carry-over (codegen still mallocs the env until S6
    consults `isDirect`).
  - `OwnershipAnalyzerTests.scala`: one new regression guard — let-bound non-capturing
    lambda passed as a HO arg schedules no `__free_closure` and is borrowed.
  - `tests/mem/consume-closure.mml`: new ASan+LSan regression — caller move-on-rebinds a
    materialized move-closure into a consuming `~f: Int -> Int` param across 1000
    iterations. Guards that the body-end `__free_closure(f)` cleanup keeps releasing the
    env malloc'd by `makeAdder`.
  - `tests/mem/direct-move-closure.mml`: new pinned regression — `let f = ~{x -> x+a}; f 41`
    leaks 16 bytes from the closure env malloc because the analyzer no longer registers
    direct move-closures as owned, while codegen still materializes their env. Expected
    to fail under ASan/LSan until S6's lowering rule for `isDirect` lambdas stops
    materializing the env. Mem harness reports 22/23 with this regression in place.
  - `ClosureCodegenTest.scala`: rewrote the "local move capturing closures free through
    their specific env destructor" fixture to use a value-position binding (`apply f 41`)
    and marked it `.ignore` pending the S6 IR-snapshot refresh.
  - `context/qa-rules-and-coding-style.md`: added section 9 (`Comments`) — code comments
    describe current code in present tense; no "no longer / was / previously"; no
    slice/plan references in source; slice notes live in plan/tracking docs.
  - Plan / tracking: marked S3 done, S4 in progress; recorded the un-ignore item against
    S6; recorded the "consuming-TypeFn-param + non-owned value → no `__free_closure`"
    tightening as an S5 carry-over (needs source-aware flow analysis).

- 2026-05-20: #255 unify-lambdas S3 — `MaterializationAnalyzer` computes `isDirect`
  - New `modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/MaterializationAnalyzer.scala`:
    three-pass walker (collect lambda bindings → discover non-direct ids via saturation-
    depth tracking → rewrite `LambdaMeta.isDirect`). Saturation floor `max(arity, 1)` keeps
    arity-0 thunks sound. Handles top-level `Bnd` lambdas and parser-lowered scoped-binding
    `App(Lambda(params=[binder], ...), arg)` shape.
  - `SemanticStage.scala`: wired between `CaptureAnalyzer` and `TypeChecker` via the
    standard `timePhase` wrapper.
  - `prettyprint/ast/Term.scala`: `LambdaMeta` rendering now includes `isDirect`.
  - `MaterializationAnalyzerTests.scala`: 9 tests covering top-level direct, recursive
    self-call, let-bound direct/value-position, lambda-literal immediate application,
    nullary top-level invoked vs used as value, let-bound nullary as value. The nullary
    lambda-literal immediate-application case is ignored pending the `TypeChecker.scala:784`
    `lambda.params.nonEmpty` guard accepting nullary heads.

- 2026-05-19: #255 unify-lambdas S1 — terminology cleanup
  - `docs/design/compiler-design.md`: retired "ordinary closure literal" / "real closure
    literal" phrasing in the local-`let` and CaptureAnalyzer phase sections; aligned with
    the spec's "scoped-binding lambda" vs "value-position lambda" vocabulary.
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/CaptureAnalyzer.scala`: comments
    and scaladoc updated to use "value-position lambda" / "scoped-binding lambda";
    behaviour unchanged.

- 2026-05-19: #255 unify-lambdas spec reframe + S2 AST addition
  - `context/specs/unify-lambdas.md`: rewrote the `## Decisions` section. Q2 collapsed to
    a single `isDirect: Boolean` field on `LambdaMeta` (3-way materialization derived
    from `(isDirect, captures.isEmpty)`); dropped the `freeVars`/`envFields` split, the
    `Escape` enum, and the `CaptureMode` enum. Added a "Lambda values are ordinary unique
    values" subsection framing the unification thesis. Extended the implementation-notes
    slice list with stack-promotion as goal 7.
  - `context/specs/unify-lambdas-plan.md`: rewrote the Q1/Q2/Q4/Q5/Q6 proposed answers
    and the matching slice descriptions to match the simplified metadata. S2 reduced to
    a single additive field; S5 reframed as "treat lambda values as ordinary unique
    values"; S11 promoted from DEFERRED to an in-scope slice with concrete files and
    acceptance criteria. Sub-issue list updated.
  - `modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/terms.scala`: added
    `isDirect: Boolean = false` to `LambdaMeta`. Pure additive change; no consumer reads
    it yet, behaviour preserved by the default.

- 2026-05-18: Mem evolution layer 4 — shared refs, `&` and `^` operators
  - `docs/brainstorming/mem/mem-evolution.md`: added Layer 4 (shared refs, `&T` type,
    opt-in refcount, resources as Drop without Clone); added "`&` is a primitive, `^`
    is a protocol operator" subsection; extended hierarchy ladder with `&T`; updated
    summary table and the uniqueness-tradeoff paragraph to point at Layer 4.
  - `docs/brainstorming/mem/shared-refs.md`: added aliasing arm of `&`, clone-out via
    `^` as Clone-protocol surface syntax, resources example, and the primitive-vs-protocol
    distinction; resolved open questions 2/4/5 against Layer 3+4; updated the current-
    direction ladder to use `^`.

- 2026-05-15: Direct lambda-head application with partial application semantics
  - ExpressionRewriter: direct lambda-head calls now lower multi-parameter lambdas into nested
    unary immediate-lambda applications, preserve partial direct application as residual lambdas,
    and route extra adjacent args through normal application/type-checking.
  - Tests: added parser and semantic regressions for direct lambda-head application, move lambda
    preservation, partial application, higher-order extra args, over-application diagnostics, and
    lambda literals as atomic arguments.

- 2026-05-15: #261 local TCO ABI materialization follow-up
  - Codegen: non-capturing let-bound tail-recursive lambdas now emit a plain loopified direct entry
    plus a closure-entry wrapper for first-class materialization.
  - Tests: added `lambda-factorial`-shaped coverage for the direct entry, wrapper forwarding, and
    `{ ptr @wrapper, ptr null }` materialized value.

- 2026-05-15: #261 separate direct-call ABI from closure-call ABI
  - Codegen: direct-callable non-capturing functions, including loopified tail-recursive functions,
    now use plain entry signatures while first-class function values keep the uniform `{ fn, env }`
    closure representation.
  - Codegen: non-capturing callable values use closure-entry wrappers where needed, capturing
    closures stay on env-bearing entries, and static null-env closure calls now lower to direct
    closure-entry calls instead of extract+indirect sequences.
  - Tests/samples: added regression coverage for direct loopified calls, higher-order loopified
    function values, dead recursive self-binding elimination, static null-env direct calls, and the
    combined function/lambda ABI sample.

- 2026-04-03: Local duplicate-name check for sequential `let` rebindings
  - Semantic duplicate checking now walks parser-lowered scoped-binding chains so repeated local
    binders in the same user scope are rejected while synthetic statement wrappers are ignored and
    real nested shadowing remains legal.
  - Tests/samples: added focused duplicate-name regressions for local rebinding and nested
    shadowing, updated closure codegen coverage to use legal nested shadowing, and rewrote the
    `astar`, `astar2`, and `astar3` heap-sift locals to avoid the old loophole.

- 2026-04-02: Runtime strip-margin helper
  - Runtime/stdlib: added `str_strip_margin` to the C runtime and injected it as a standard
    library string helper that returns a freshly allocated `String`.
  - Samples: updated `mml/samples/astar3.mml` so `main` parses command-line wall arguments and the
    help text is rendered through `str_strip_margin`; added
    `mml/samples/str_strip_margin.mml` as a focused sample for the helper.

- 2026-04-01: #253 QA test infra cleanup
  - Tests: moved shared AST-shape helpers into `mml.mmlclib.test.extractors`, documented the
    `TX*` helpers with syntax-oriented Scaladoc/examples, and added small inline comments where the
    test-only traversal logic was non-obvious.
  - Tests: migrated the parser/semantic ownership-heavy suites to direct
    `mml.mmlclib.test.extractors.*` imports, extracted shared lambda/traversal helpers, and
    removed repeated local AST walkers from ownership-oriented tests.
  - Tests: removed the obsolete `mml.mmlclib.test.TestExtractors` compatibility shim after the
    direct-import migration, leaving the shared extractor package as the single supported test
    helper entry point.

- 2026-04-01: #252 QA Parser
  - Parser docs: added syntax-oriented Scaladoc across the full parser package so the grammar
    entry points, helper combinators, and support utilities read as a guided parser walkthrough.
  - Examples: documented top-level members, expressions, local `let` / inner `fn` lowering,
    lambdas, selections, conditionals, tuples, native syntax, literals, and type syntax with
    concrete MML snippets next to the combinators that parse them.

- 2026-04-01: #251 update compiler design doc for current AST and semantic pipeline
  - Docs: rewrote `docs/design/compiler-design.md` to describe the current single-AST pipeline,
    parser lowering for lambdas, local bindings, and statement sequencing, plus the actual
    semantic phase order now that capture analysis, closure env synthesis, and final reindexing are
    part of the flow.
  - Docs: refreshed the closure / ownership sections to match current borrow-vs-move closure
    semantics, immediate lambda application behavior, and the current diagnostic/escape rules.
  - Docs: tightened the prose and terminology in the design doc so it reads as technical design
    documentation rather than a stale phase inventory.

- 2026-04-01: Refresh closure docs after borrow-by-default capture changes
  - Docs: updated `docs/memory-model.md` to describe borrow closures vs move closures, stack vs
    heap closure environments, borrow-closure escape restrictions, and the current `~` closure
    syntax for both lambda literals and inner functions.
  - Docs: trimmed `docs/language-reference.md` so it documents the surface closure syntax and
    points to the memory-model doc for detailed ownership semantics, while removing stale
    closure-capture wording that no longer matches the implementation.

- 2026-03-31: #258 fix bogus borrow-escape on scalar returns in non-escaping local fns
  - OwnershipAnalyzer: scoped local helpers now derive their effective return type from the
    computed `TypeFn` result instead of treating the whole callable type as a heap-return signal,
    removing the bogus `Cannot return borrowed value 'count'` path for parser-lowered inner `fn`
    and let-bound lambdas.
  - Ownership diagnostics: added `BorrowedValuePassedToConsumingParam` and rewired the printer /
    LSP / source-snippet paths so borrowed captured heap bindings passed to consuming params get a
    specific error instead of the misleading `must be the last use` message.
  - Tests/samples: added ownership regressions for inner-`fn` and let-bound scalar-return parity,
    updated constructor/borrowed-capture expectations to the new diagnostic, and simplified
    `mml/samples/nqueens.mml` so it compiles without unnecessary `~` annotations.

- 2026-03-31: #257 LSP callable semantic token coloring
  - LSP: semantic token classification now colors source-level callable values as `function`
    based on effective `TypeFn` type, covering inner functions, callable let-bindings, and
    higher-order callable params.
  - LSP: fixed `elif` token emission so nested lowered `Cond` nodes no longer paint the first two
    characters of the following term as a keyword token.
  - Tests: added focused `SemanticTokensTests` coverage for inner-function refs, callable locals,
    callable params, and the `elif` coloring regression.

- 2026-03-29: #188 close loopified borrow-closure validator follow-ups
  - Codegen: loopified borrow-closure validation now clears rebound active names, respects lambda binder shadowing, and permits immediately-invoked borrow lambdas while keeping the borrow-closure forwarding/reuse checks.
  - Tests: added loopified regression coverage for rebinding shadowing, lambda-parameter shadowing, and the direct-invocation validator path.

- 2026-03-29: #188 loopified borrow-closure env hoist with tracked validator follow-ups pending
  - Codegen: function emission now supports an entry-block prologue so borrow closure env `alloca`s created on loopified paths can be hoisted out of repeated execution while move closures keep their existing heap/destructor flow.
  - Loopified borrow-closure validation: added conservative codegen-time checks for borrow closures that may survive across iterations; the current shadowing / immediate-invocation regressions are tracked above and remain pending.
  - Tests: added closure codegen coverage for entry-block hoisting and for rejecting loop-carried borrow closures.

- 2026-03-29: #188 stabilize forward-reference reorder and close borrow-closure return-wrapper escape
  - TypeChecker: topological reordering now derives queue seeding, dependency release order, and cycle fill from source-ordered member ids so unrelated bindings keep source order while forward references still reorder correctly.
  - OwnershipAnalyzer: `returnedBorrowClosures` now follows returned scoped-binding wrappers only when the wrapper body actually returns the bound value, covering parser-lowered `let` / local-`fn` `App(Lambda(...), arg)` escape cases without flagging non-escaping borrow closures.
  - Tests: added regression coverage for stable reorder preservation and for borrow-capturing closure escape through both `let` bindings and local inner-function returns.

- 2026-03-29: #188 Reject borrow-capturing closures that escape via return
  - OwnershipAnalyzer: added `returnedBorrowClosures` to detect borrow-capturing lambda literals in return position; unconditional check (not gated behind return type).
  - New error: `BorrowClosureEscapeViaReturn` with full printer/LSP/source-snippet wiring.
  - Tests: added ownership tests for borrow-escape rejection, move-escape acceptance, and non-capturing acceptance.
  - Sample: `mml/samples/mem/borrow-closure-escape.mml` demonstrates the error.

- 2026-03-29: Lambda body trailing semicolon now optional
  - Parser: `lambdaBodyExprP` accepts either `;` or lookahead `}` as body terminator.
  - `{ x -> x }` and `{ x -> x; }` are both valid; `}` acts as implicit terminator.

- 2026-03-29: #188 Borrow-by-default captures with explicit `~` move syntax
  - AST: added `Lambda.isMove: Boolean = false`; default = borrow captures, `true` = move.
  - Parser: `~` removed from operator charset; `~{...}` parses as move lambda, `fn ~name(...)` as move inner function.
  - ClosureMemoryFnGenerator: borrow env structs have no `__dtor` field; destructors and `__free_closure` generated only for move lambdas.
  - OwnershipAnalyzer: borrow captures leave outer binding owned (multiple closures can share); move captures transfer ownership (current behavior). Escape analysis extended to cover `TypeFn` return types.
  - Codegen: borrow closures use `alloca` (stack env, no malloc/free); move closures use `malloc` with destructors. Capture field offset parameterized (0 for borrow, 1 for move).
  - Tests: updated ownership, codegen, TBAA tests for borrow-by-default; added borrow sharing and alloca codegen tests.
  - Samples/mem: escaping closures updated to `~{...}`; new `borrow-capture.mml` mem test (21/21 ASan pass).

- 2026-03-29: #188 3.5.1 Literal heap capture auto-cloning
  - AST: added `Capture` enum (`CapturedRef` / `CapturedLiteral`) to distinguish plain captures from literals that need cloning; `Lambda.captures` changed from `List[Ref]` to `List[Capture]`.
  - Ownership: `Literal` state heap captures are no longer rejected; the ownership analyzer resolves the clone function ID and upgrades them to `CapturedLiteral`.
  - Codegen: `emitCallSiteEnv` emits an ABI-lowered `__clone_T` call for `CapturedLiteral` captures before storing into the env struct.
  - Mechanical: `CaptureAnalyzer`, `ClosureMemoryFnGenerator`, `TypeChecker`, `FunctionEmitter`, and tests updated for `Capture` unwrapping.

- 2026-03-29: TypeNameResolver nominal-metadata cleanup
  - Codegen metadata: deleted `TypeNameResolver.scala`, added a standalone top-level nominal-name helper, and rewired emitter call sites so TBAA, alias-scope, and related metadata paths derive names from nominal AST types instead of reverse-mapping raw LLVM layouts.
  - Correctness: metadata name resolution now fails fast when a bare `NativePrimitive` or `NativePointer` reaches a path that requires a nominal type name, exposing real upstream type leaks instead of guessing aliases such as `Int` or `Bool`.
  - Tests: updated `TbaaEmissionTest` fixtures to use legal nominal refs/resolvables rather than illegal bare-native struct fields so the coverage matches parser-produced AST shapes.

- 2026-03-28: #188 lambda/codegen QA batch — 3.4-QA.19, 3.4-QA.20, 3.4-QA.21, 3.4-QA.26, 3.4-QA.27, 3.4-QA.28
  - Test infra / lambda semantics: added shared `TX*` lambda/test extractors in `TestExtractors.scala` and rewrote the lambda grammar, capture-analysis, typechecker, and ownership tests to assert semantic intent through shared extractors/resolved ids instead of brittle shape- and name-coupled traversal helpers.
  - Closure memory generation: `ClosureMemoryFnGenerator` now traverses tuples and selection qualifiers, builds capture type maps with folds instead of mutable builders/early returns, and tags lambdas nested under qualifiers with semantic `envStructName` metadata; added focused coverage in `ClosureMemoryFnGeneratorTests`.
  - Closure env codegen/TBAA: capture-site env setup now resolves and uses the semantic closure env `TypeStruct`, emits stores against `%struct.<env-name>` rather than ad-hoc local names, and attaches field-level TBAA metadata to destructor/capture stores; `ClosureCodegenTest` now covers semantic env naming and capture-site TBAA tagging.
  - Type-name resolution: removed the old package-level `getMmlTypeName` helper, routed emitter call sites through `TypeNameResolver`, added single-element `TypeGroup` handling and broader fallback cases there, and preserved alias identity for `TypeAlias` refs so metadata paths keep distinct MML names such as `MyInt`, `Int`, and `SizeT`; `TbaaEmissionTest` now asserts aliased struct-field metadata preserves alias identity.
  - AST/tests: `Term.withTypeAsc` now spells out the ignored term cases explicitly, and `TermTests` pins the current behavior for supported literals/invalid expressions versus constructor passthrough.

- 2026-03-28: #188 QA cleanup batch — 3.4-QA.15, 3.4-QA.17, 3.4-QA.22, 3.4-QA.24
  - Ownership: replaced the anonymous 5-tuple free-tracking payload with an `OwnedBinding` case class in `OwnershipAnalyzer`.
  - Closure/codegen/runtime: removed the `asInstanceOf` cast from `ClosureMemoryFnGenerator.tagLambdas`, normalized the new closure/codegen paths onto Cats `.asRight`/`.asLeft`/`.some`/`.none` style, and dropped `FORCE_INLINE` from non-hot runtime string/IO helpers.


- 2026-03-28: #188 3.4-QA.14 TypeFn non-closure function-value lowering
  - Semantics/codegen: bare callable refs in argument position now eta-expand into first-class function values only when undersaturated, preserving local shadowing, and call lowering now routes non-direct callable refs through the shared indirect fat-pointer path instead of assuming every `TypeFn` ref is a direct symbol.
  - Tests/samples: added semantic and codegen coverage for higher-order named function arguments, shadowed local callable parameters, and global function-valued bindings; added `mml/samples/typefn-nonclosure-values.mml` as a focused sample.

- 2026-03-28: #188 3.4-QA.13 nullary callable canonicalization
  - Types/parser/typechecker: callable types now use a non-empty parameter list, nullary callables are canonicalized as `Unit -> R`, and the previous special compatibility path between zero-arity and `Unit` thunks was removed.
  - Codegen/LSP/printing: `TypeFn` consumers now traverse `NonEmptyList` parameter types consistently, and user-facing formatting/docs now present nullary callable signatures as `Unit -> ...`.
  - Tests: added semantic coverage for nullary function references and nullary lambdas having `Unit -> R` types, and updated affected grammar/codegen expectations.


- 2026-03-28: #188 3.4-QA.30 duplicate heap capture rejection
  - Ownership: capturing the same owned heap binding into a second closure now fails during ownership analysis with a dedicated moved-capture diagnostic instead of slipping through to runtime double-free.
  - Tests/samples: added `OwnershipAnalyzerTests` coverage for duplicate-vs-borrowed helper capture flows, and updated `mml/samples/raytracer3.mml` so `render_rows` is the sole heap-state owner while sibling helpers take `buf`/row arrays by parameter.

- 2026-03-28: #188 Raytracer 3 sample follow-up in progress
  - Samples: added `mml/samples/raytracer3.mml` as the fully local-helper follow-up to `raytracer2`, keeping the original `raytracer2` header comments as historical context and documenting the current ownership/codegen caveats inline in the new sample.
  - Tracking: added QA.29 under the lambda/codegen follow-ups for the newly exposed P1 bug where capturing a whole struct value in local-helper closures can emit invalid LLVM IR (`raytracer3` whole-`Camera` capture case).


- 2026-03-28: #188 3.4-QA.11 closure free dispatch consolidation
  - Codegen: closure destructors now carry explicit `DestructorKind` metadata, closure free calls adapt fat pointers to env pointers once, and `__free_closure` now emits its null-guarded dtor dispatch in the generated function body instead of inlining it at each call site.
  - Closure memory generation: generated per-env and universal closure destructors are tagged explicitly, removing raw string-prefix coupling from codegen dispatch and closing the paired QA.23 naming-coupling debt.
  - Tests: added `ClosureCodegenTest` coverage for escaped closures freeing through generated `__free_closure` and local capturing closures freeing through their specific env destructor.


- 2026-03-28: #188 3.4-QA.10 mergeSubState deferred-state sync
  - Codegen: deferred lambda-body state merge now preserves the sub-run `CodeGenState` wholesale and restores only the parent output/register context, removing the manual field-sync maintenance hazard in `ExpressionCompiler`.
  - Tests: added `ClosureCodegenTest` coverage that exercises deferred lambda-body string/TBAA emission so metadata produced inside deferred bodies must survive into the final module IR.


- 2026-03-28: #188 3.4-QA.6 real closure env on recursive capturing lambdas
  - Codegen: recursive let-bound capturing lambdas now rebuild their self fat-pointer from the live hidden `%env` parameter inside the deferred function body instead of self-calling through `{ ptr @fn, ptr null }`.
  - Applications/codegen plumbing: recursive let-binding preallocation now reserves the non-capturing self stub only for non-capturing lambdas; capturing lambdas defer self binding until function-body codegen.
  - Tests/samples: added `ClosureCodegenTest` coverage for the null-env regression and added `mml/samples/recursive-tail-inner-captures-sibling.mml` alongside the existing non-tail sibling-capture sample.


- 2026-03-27: #188 3.4-QA.25 TypeFn closure env TBAA lowering
  - Codegen/TBAA: `TypeNameResolver` now gives `TypeFn` a stable MML type name (`Function`) so closure env structs with captured function values lower through TBAA/type-name resolution instead of failing.
  - Struct layout: closure env TBAA generation now accepts captured `TypeFn` fields in env structs, including the sibling-local-helper shape exercised by inner functions.
  - Tests/samples: added `TbaaEmissionTest` coverage for closure env fat-pointer fields and a focused sample for the inner-function sibling capture case.

- 2026-03-27: #188 Ptr parsing and lowering
  - Parser/native types: `@native[t=ptr]` now parses as `NativePrimitive("ptr")`; `@native[t=*...]` remains `NativePointer(...)`.
  - Stdlib/codegen: `RawPtr` now lowers as opaque `ptr`; pointer-like classification and native `noalias` checks now include opaque pointers.
  - LLVM emission: load/store helper paths now emit opaque-pointer operands as `ptr`, avoiding invalid `ptr*` IR in raw-pointer flows.
  - Tests: added grammar/codegen coverage for `t=ptr`, opaque-pointer `noalias`, and closure env/TBAA expectations for raw-pointer slots.
  -

- 2026-03-27: #245 Inner function syntax
  - Parser: added local `fn name(...): Ret = ... ; expr` surface syntax in `expressions.scala`.
  - Tests: grammar, capture analysis, and typechecker coverage added for typed and recursive inner functions.
  - Docs: language reference now documents inner functions as sugar for local let-bound lambdas.
  - Samples: added `mml/samples/readline-loop-inner-fn.mml`; `mml/samples/raytrace2.mml` now documents
    the shipped sample compromise and the deferred fully-local-helper `TypeFn` closure bug.
  - Verification already completed in-session: targeted tests, fast samples, full suite, publish,
    benchmarks, installed `mmlc` recursive inner-function check, and direct runs of the new
    readline sample / built `raytrace2`.

- 2026-03-26: No-`end` syntax
  - Parser: removed `end` from conditional syntax; nested parser frames now close with semicolons only.
  - Parser: function, operator, conditional, and lambda bodies now require their own final expression `;`.
  - Tests/tooling: migrated Scala parser/semantic/codegen/LSP fixtures to the new semicolon ownership rules.
  - Repo-wide `.mml`: migrated samples, benchmarks, mem harness inputs, and intentional negative fixtures so
    positives compile and negatives fail for their intended reason instead of stale syntax.
  - Docs: refreshed syntax documentation, including `docs/language-reference.md`.
  - Verification: `sbtn "scalafmtAll; scalafixAll; test; mmlcPublishLocal"` passed (`337/337`);
    `make -C benchmark mml` passed; `tests/mem/run.sh` passed (`19/19`);
    positive standalone front-end sweep passed for all compileable checked-in `.mml` files.

- 2026-03-25: #246 LLVM IR VS Code extension
  - Added a standalone VS Code extension under `tooling/vscode-llvm-ir` for `.ll` files.
  - Implemented editor-side symbol indexing, hover, go-to-definition, find-references, and
    document outline support for LLVM IR symbols.
  - Added explicit LLVM IR output/context-menu commands and a separate installer script
    `tooling/install-vscode-llvm-ir-extension.sh`.
- 2026-03-24: #188 Phase 3.5 — heap-type capture ownership (move semantics + env field free)
  - OwnershipAnalyzer: heap-type captures move into env; borrowed captures → error.
  - Captured heap bindings set to Borrowed inside lambda body (env owns them).
  - Codegen: env destructor emits GEP+load+free for each heap field, ABI-lowered args.
  - `sizeOfLlvmStructResolved`: state-aware struct sizing resolves named types for env malloc.
  - New `CapturedBorrowedHeapBinding` error + printer/LSP/extractor wiring.
  - New mem test: `tests/mem/closure-heap-capture.mml` (19/19 ASan+LSan pass).
- 2026-03-24: #188 3.4-QA P1 batch — QA.3, QA.4, QA.5, QA.8
  - QA.3: `sizeOfLlvmStruct` replaces naive sum with alignment-padded struct sizing for env malloc.
  - QA.4: `IdentityHashMap` for lambda→envStructName (reference equality, not structural).
  - QA.4: Refactored `collectCapturingLambdas` from mutable vars to pure fold.
  - QA.5: Removed UUID from `paramId`; counter-based env names already ensure uniqueness.
  - QA.8: Null guard in `emitClosureFreeViaEnvDtor` — non-capturing fns (null env) skip dtor.
  - QA.8: `exitBlock` on `CompileResult` so tail-rec PHI tracks through null-guard blocks.
  - Also closes QA.18 (same root cause as QA.3).
  - 336/336 tests, 18/18 mem tests, benchmarks compile.
- 2026-03-24: #188 Nested lambda workstream A+B+C — capturing lambdas + TCO
  - QA.1 (Phase A): Capturing lambdas preserve call-site IR; output reset conditioned on `isLiteral`.
  - QA.2 (Phase B): Counter-suffixed unique symbols for let-bound lambda definitions.
  - QA.7 (Phase C): TCO for capturing lambdas.
    - Extracted `emitCallSiteEnv` + `EnvSetupResult` (shared env setup for regular and tail-rec paths).
    - Extracted `emitCaptureLoads` as package-level function in FunctionEmitter.
    - `compileTailRecursiveLambda`: loads captures in entry block, adjusted phi start, merges capture scope.
    - `extractSelfCallFromAccumulated`: handles OwnershipAnalyzer `__ownership_result` wrapper in tail position.
  - 336/336 unit tests, 18/18 ASan mem tests pass. Leaks-mode pending.
  - Known limitation: heap-type captures share buffer pointer (Phase 3.5).
- 2026-03-22: #188 3.4-QA.9 — Replace mutable vars in compileCapturingLambda with foldLeft.
- 2026-03-22: Update language reference and memory model docs for lambdas/closures.
- 2026-03-22: #188 Phase 3.4 — closure ownership integration
  - ClosureMemoryFnGenerator: synthesizes env TypeStruct (with embedded dtor ptr at field 0) + per-env free functions + universal `__free_closure`.
  - OwnershipAnalyzer: capturing lambdas tracked as owned values, free calls inserted at scope exit.
  - Codegen: env struct includes dtor pointer; universal free dispatches via dtor; env ptr extracted from fat pointer at call site.
  - Stdlib: `RawPtr` type, `mml_free_raw` function. C runtime: `mml_free_raw`.
  - TypeChecker fix: propagate typeSpec to Lambda.captures (pre-existing bug).
  - All mem tests pass, including closure-capture (0 leaks).
- 2026-03-22: #244 bottom-up lambda param inference
  - TypeChecker: infer still-untyped lambda params from monomorphic body usage sites.
  - Supports simple let-alias propagation and capture-assisted anchors.
  - Adds dedicated conflict / no-anchor lambda inference errors and LSP/error-printer plumbing.
  - Tests cover operator/function anchors, alias chains, captures, conflicts, and top-down priority.
  - Sample: `mml/samples/lambda-infer-args.mml` now demonstrates unannotated lambda param inference.
- 2026-03-21: runtime — add FORCE_INLINE to string/IO functions.
  - `readline`, `print`, `println`, `concat`, `substring`, `free_string`,
    `string_builder_append`, `string_builder_finalize`, `to_cstr`.
- 2026-03-21: #188 Phase 2 QA — let-bound lambdas: stable names, TCO, direct self-calls.
  - TypeResolver: resolve param typeAsc in expression-level lambdas (4 cases missed params).
  - Stable names: `mangleName(param.name)` replaces `allocAnonFnName`.
  - TailRecursionDetector: traverse let-binding chains, detect self-recursion via binding param.
  - Codegen: TCO deferred emission, generalized `isSelfRef`/`findTailRecBody`.
- 2026-03-21: #188 Phase 2 QA — type ascription, recursive lets, codegen fixes.
  - General term-level type ascription in parser (`Term.withTypeAsc`).
  - Lambda `}: Type` return ascription flows as expected type for body.
  - RefResolver: let-binding name in scope during arg resolution.
  - TypeChecker: pre-seed binding type from lambda typeAsc for recursive lets.
  - Codegen: pre-allocate anon fn name for recursive let-bound lambda self-calls.
- 2026-03-21: #188 Phase 2 — lambda codegen for non-capturing lambdas.
  - TypeChecker: infer lambda param types from call-site expectedType.
  - `getLlvmType(TypeFn)` → `"ptr"` (opaque function pointer).
  - `compileLambdaLiteral`: expression-position lambdas to internal LLVM functions.
  - `compileIndirectCall`: call through function pointers (TypeFn in scope).
  - `CodeGenState`: `deferredDefinitions` + `nextAnonFnId`.
  - Runtime: `str_to_int` panics on invalid input, `mml_panic` helper.
- 2026-03-21: #188 Phase 1 — parser support for literal lambdas.
  - `arrowKw` keyword, `lambdaLitP` parser combinator in `expressions.scala`.
  - Wired into `termP`/`termMemberP`. Reuse `arrowKw` in type arrow parsing.
  - Guard `->` from operator parsing in `identifiers.scala`.
- 2026-03-21: Fix #243: `isMoveOnRebind` now moves native heap types
  - `isMoveOnRebind` uses `TypeUtils.isHeapType` instead of `isStructWithHeapFields`.
