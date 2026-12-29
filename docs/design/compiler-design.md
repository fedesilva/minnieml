# MinnieML: Compiler Implementation

This document describes how the MML compiler processes programs: the tree it works on, the main
rewrites it performs, and how those rewrites flow into codegen.

The compiler uses one evolving AST from parsing through codegen. There is no separate core tree or
mid-level IR between the frontend and backend. Phases keep rewriting the same lambda-shaped model:
they add synthetic nodes, assign stable IDs, record captures, attach metadata, insert ownership
wrappers, and annotate types in place.

## Table of contents
6. [AST structure](#6-ast-structure)
7. [Parser architecture](#7-parser-architecture)
8. [Stages and semantic pipeline](#8-stages-and-semantic-pipeline)
9. [Standard library injection](#9-standard-library-injection)
10. [Error handling strategy](#10-error-handling-strategy)
11. [Code generation: native templates](#11-code-generation-native-templates)
12. [Code generation: struct constructors](#12-code-generation-struct-constructors)
Appendix A. [Source tree overview](#appendix-a-source-tree-overview)

---

## 6. AST structure

The Abstract Syntax Tree is organized into several node categories.

### Core traits

#### `AstNode`
Base trait for all AST nodes.

#### `FromSource`
Nodes that have source location information (`SrcSpan`).

#### `Typeable`
Nodes that can have types, containing:
- `typeSpec: Option[TypeSpec]` - **Computed type** by the compiler
- `typeAsc: Option[TypeSpec]` - **User-declared type** from source

#### `Resolvable`
Nodes that can be referenced by name (named declarations, `FnParam`, and `Field`).
Each `Resolvable` (and `ResolvableType`) carries a stable `id: Option[String]` used for soft references.

### Module structure

```scala
Module(
  span: SrcSpan,
  name: String,
  visibility: Visibility,  // Public, Protected, Private
  members: List[Member],
  docComment: Option[DocComment],
  sourcePath: Option[String],
  resolvables: ResolvablesIndex,
  linkDirective: Option[LinkDirective]
)
```

- **Top-level modules**: The CLI/test harness always provides a module name derived from the source path; there is no `module` keyword at file scope. The parser reads the optional link header and top-level members until EOF, wrapping them in a `Module`.
- **Link header**: One optional `@link["name", ...];` precedes the members. `LinkDirective`
  retains its span and ordered `LinkEntry` values, each with a name and source span.
  Ingestion copies entries into `CompilerState.linkEntries`; semantic module copies preserve
  the header. Malformed or misplaced headers produce recoverable `ParsingMemberError` nodes.
- **Doc comments**: File-level doc comments apply to the first member; the parser does not attach them to the synthetic top-level module node.
- **Visibility**: The AST records three levels (`Public`, `Protected`, `Private`), but access restrictions are not yet enforced. See semantics doc for meaning.

### Members

Top-level declarations in a module:

#### Declarations (`Decl`)
All declarations extend `Decl`, which provides source information, documentation, and a
stable ID. Named declarations also extend `Resolvable`. `Typeable` is independent and is
mixed into `Bnd`, `TypeDef`, and `TypeAlias`; `TypeStruct` is itself a type and does not
carry computed or ascribed type fields.

Declarations include:

- `Bnd` - All value bindings, functions, and operators (with `Lambda` body and optional `BindingMeta`)
- `TypeDef` - New type definitions
- `TypeAlias` - Type aliases
- `TypeStruct` - Nominal record types
- `Protocol` - A protocol with one type parameter, prerequisite constraints, and signatures
- `ProtocolSignature` - A function or operator signature with ordered member-local binders and constraints
- `ProtocolInstance` - An unnamed declaration supplying a protocol reference, concrete type,
  and ordinary member bindings

The parser accepts one-parameter protocol declarations with prerequisites, required signatures,
and concrete instances with ordinary Lambda bodies. Default bodies and parameterized instances
receive unsupported-feature diagnostics. `ProtocolRef` retains its source name and an optional
resolved protocol ID. Instances carry their own stable IDs without
inventing source names. Visibility remains on the concrete declarations that expose it.

Instance member types and operator attributes may be omitted in source. `ProtocolInstanceMember`
retains the written operator attributes beside its binding; the parsed binding has no callable
metadata yet. `BindingMeta.kind` distinguishes functions, constructors, destructors, and operators.
`BindingKind.Operator` requires integer precedence and concrete associativity; its constructor
defaults to precedence 50 and left associativity. Parsing supplies arity-specific defaults,
including right associativity for unary operators. Free operators receive their ordinary
defaults during parsing; instance operators inherit the signature's precedence. `ProtocolChecker`
verifies each instance
against its protocol, supplies omitted types and attributes, and moves each body into the module's
ordinary bindings. The instance retains the binding IDs in `memberIds`, with no second body copy.
Written type annotations retain their source nodes; inherited annotations have derived origins.
Each member with local binders lowers to an ordinary generic function. Its lambda shares the
signature's binder identities and requirements. Checking the template validates the body even
when no call instantiates it.

`ProtocolRegistry` records protocol and signature IDs, unique concrete instances, and the binding
ID implementing each instance signature. Lookups read current nodes from `ResolvablesIndex`.
Instance identity follows aliases: if `Count` aliases `Int`, `Num Count` and `Num Int` identify
the same instance. Distinct nominal types remain distinct even with the same native layout.
Lexical candidate lookup preserves visible signatures until later phases select an instance.
`CompilerState.protocols` carries the registry between phases. Signature checking and instance
lowering populate it. Name resolution uses its lexical candidate lookup; type checking retrieves
the current concrete member bindings through the same registry.

Rejected instances retain their uniqueness keys and diagnostic causes, but offer no candidates.
For example, an incomplete `Num Bool` instance must neither admit a second `Num Bool` nor break
valid Int arithmetic. Rejected signatures retain their declaration-error causes for reference
recovery. An unmarked missing association remains an internal registry error.

`ast.queries.DeclarationQueries` reads callable metadata, source names, and instance member IDs
from AST nodes. Shared name matching accepts both internal and source names for bindings; other
resolvable nodes use their source names. Its module-binding lookup preserves member order without
applying lexical shadowing or registry validation. These facts are shared by semantic processing,
diagnostics, and codegen. Recorded member IDs do not establish registration or validity; registry
associations remain authoritative.

`ast.queries.ValueScope` stores value-declaration IDs in lexical levels, innermost first. Module
levels contain ordinary bindings and protocol signatures, excluding recorded instance
implementations;
nested levels add assigned parameter IDs. Scope construction omits declarations without IDs.
ProtocolRegistry.visibleCandidates validates every indexed ID in each visited level, then stops at
the nearest matching name. It preserves candidate order and declaration-failure causes. Operator
arity selection belongs to OperatorQueries after lexical lookup, so a local name hides an outer
operator regardless of arity. Registry associations remain the authority for concrete implementations.

Entry-point validation and emission share a lookup that excludes lowered instance member IDs:
a protocol member named `main` does not supply the executable's entry point. Editor reference
search uses registry associations to find selected calls across all implementations of a signature;
searching a concrete member retains that implementation's scope. Searching an instance's protocol
name finds calls to any of that instance's members; selecting its concrete type retains ordinary
type navigation. Definition requests on selected protocol calls lead to the required signature.
Implementation requests on a protocol lead to written instance headers, and requests on a signature
lead to its concrete member declarations. These editor projections use the registry's binding,
signature, and instance IDs without changing the selected executable target.

Protocol headers, member signatures, and functions retain their written `TypeVariableConstraints`,
including each protocol reference's resolved ID and name span. `AstLookup` shares constraint lookup between
these declarations for hover, definition, references, and implementation navigation. Constraint
references select the named protocol, so implementation navigation lists that protocol's accepted
instances. Reference searches collect only written clauses, not the registry's transitive closure.
`SemanticTokens` uses the same constraint-token collector for these declarations. Inherited
instance clauses carry derived origins so their tokens appear only on the signature. AST printing
shows a member's binders and requirements in declaration order. Definition lookup follows the
binder ID to its first written occurrence, including from inside an instance body. Generic source
templates retain these locations through specialization. `SourceDeclarations` omits concrete
copies from editor queries.

The Tree-sitter editing grammar shares `where_clause` across protocol headers, member signatures,
and top-level or local functions. Entries pair a type variable with `&`-separated protocol names.
Commas separate entries. Zed highlights `where` as a keyword inside this clause. Elsewhere it
can be an ordinary identifier. The compiler validates scope, duplicates, cycles, and instance
requirements; the editor grammar provides syntax and recovery while a header is being edited.

**Bnd with BindingMeta**: Functions and operators are represented as `Bnd` nodes containing a `Lambda` body and `BindingMeta`:
```scala
Bnd(
  name: String,           // mangled name for operators (e.g., "op.plus.2")
  value: Expr,            // contains Lambda with params and body
  meta: Option[BindingMeta], // kind, arity, originalName, mangledName, inlineHint
  id: Option[String]         // stable soft-reference ID
)
```


### Terms

Expressions are built from terms:

#### Expression structures
- **`Expr`**: Sequence of terms that form an expression
- **`Sequence`** holds the element expressions of an array literal in source order.
- **`Indexed`** holds the receiver, index, optional replacement and the choice of
  checked or unchecked access.
- **`TermGroup`**: Parenthesized expression `(expr)`
- **`Cond`**: Conditional expression `if cond then expr1 else expr2`
- **`App`**: Function application (curried: `f x y` becomes `((f x) y)`)
  - The `fn` field uses `Callee`, an alias for `Ref | App | Lambda`; parser-lowered scoped
    bindings and direct lambda application rely on the `Lambda` case.
- **`FnTypeApp`**: Parsed candidate type arguments with their callee and source locations.
  Syntactically certain forms such as `identity (Int -> Int)` use this node. Ambiguous
  uppercase arguments such as `f Person` remain ordinary reference/group terms until
  semantic resolution can distinguish a type argument from a constructor value.
- **`Lambda`**: First-class callable value used for:
  - top-level `fn` / `op` bodies wrapped in `Bnd`
  - literal lambdas (`{ x -> body }`, `~{ x -> body }`)
  - local `fn` sugar lowered by the parser to a scoped binding of a `Lambda`
  - synthetic statement / let wrappers introduced during parsing and later rewrites
  - Carries `params`, `body`, `captures`, optional `LambdaMeta`, and `isMove` for explicit move
    capture syntax
  - Retains ordered `typeParams` and `constraints` for generic functions. Parsing leaves
    `typeParams` empty even for generic functions: scoped resolution must collect binders
    from annotations and assign their identities. Each `TypeVariableConstraints` entry
    pairs a variable with ordered `TypeConstraint` values. Both declarations belong to the
    type model in `ast/types.scala`; `TypeConstraint` reuses the protocol model's `ProtocolRef`.
- **`YieldOwnership`**: Supplies a value and a Boolean ownership witness at a scoped result.
- **`BindOwnership`**: Evaluates an initializer that yields both results, binds its value and
  witness parameters, and evaluates one continuation body. These ownership-analysis nodes keep
  the original value type; they do not introduce a source tuple or a function-return ABI.

#### Closure captures

```scala
enum Capture:
  case CapturedRef(ref: Ref)
  case CapturedLiteral(ref: Ref, cloneFnId: String)
  case CapturedConditional(ref: Ref, witness: Ref, cloneFnId: String)
  case OwnedClosure(ref: Ref, targetId: String)
  case BorrowedRef(ref: Ref)
```

- `CapturedRef` is the regular capture path.
- `CapturedLiteral` marks a captured value that must be cloned when the closure environment is
  materialized.
- `CapturedConditional` uses a resolved creation-scope witness to move the owned alternative or
  clone the literal alternative. The environment receives an owned payload, without a witness
  field.
- `OwnedClosure` records a function capture whose ownership transfers to the environment,
  including the resolved destructor target ID used for cleanup.
- `BorrowedRef` records a capture that does not transfer ownership to the environment.
- The parser always emits `captures = Nil`; later semantic phases discover, classify, and type
  captures.

#### Values
- **`Ref`**: Reference to a declaration or parameter
  - Contains `resolvedId: Option[String]` - ID of the resolved target (soft reference)
  - Contains `candidateIds: List[String]` - potential resolution IDs during name resolution
  - During reference resolution, `explicitTypeArgs` holds the longest viable prefix of written
    type arguments, or all supplied types if no prefix fits. When several lengths fit, `argumentPrefixes` records each one. The checked reference retains only the selected declaration's type arguments.
  - `typeArgs` records the checked substitution in the generic declaration's binder order.
    `protocolType` records the type that justifies a deferred protocol operation.
    A rigid variable needs a constraint on its own binder. Array cloning can also
    qualify through the element type before a concrete clone function exists.
    The reference keeps the protocol signature ID until specialization selects the body.
- **`LiteralInt`, `LiteralFloat`, `LiteralDouble`, `LiteralString`, `LiteralBool`, `LiteralUnit`**
- **`Tuple`**: Tuple of expressions `(expr1, expr2, ...)`
- **`Placeholder`**: Pattern matching placeholder `_`
- **`Hole`**: Typed hole `???` (for incomplete code)

#### Marker nodes
- **`IntrinsicImpl`** is a compiler-supplied function body. Its `ArrayOp` identifies
  the operation through specialization. The optional `elementHelper` identifies
  the function that clones or destroys an element.
- **`DataConstructor`**: Marker node for struct constructor bodies. It is not a callable
  function. It tells codegen to emit struct assembly in the enclosing function
  (alloca, store fields, load, return). The constructor's parameters become the field values.
  Only appears as the sole term in a generated `__mk_StructName` function body.

#### Destruction operations

These compiler-internal expressions all return `Unit`:

- **`DestroyClosure`** evaluates a function operand once, extracts its environment pointer,
  and calls a destructor identified by its resolved ID.
- **`DestroyClosureEnvironment`** takes a `RawPtr` operand, a layout ID, and ordered field
  cleanup entries. It destroys those fields and then releases the environment storage.
- **`DispatchClosureDestructor`** takes a `RawPtr` operand. Null is a no-op; otherwise it
  invokes the destructor pointer stored in the environment, which owns the storage release.

Field cleanup entries identify both the field and destructor by stable IDs. `Value` entries
call native or struct destructors; `Closure` entries destroy owned function captures.
Ordinary struct destructors contain generated field calls and `DestroyClosure` operations in
field declaration order. `StructDestructorBodyGenerator` completes function-bearing struct
bodies after closure helpers are registered and before ownership analysis. Function fields have
resolved field IDs, and the resolvables index includes their declarations.

### Type Specifications (`TypeSpec`)

```scala
// Type references
TypeRef(name: String, resolvedId: Option[String], candidateIds: List[String])

// Native types (from C/LLVM)
NativePrimitive(llvmType: String)        // e.g., "i64", "float"
NativePointer(llvmType: String)          // e.g., "*i8"
NativeStruct(fields: Map[String, TypeSpec])

// Function types
ParameterType(tpe: Type, evaluation: Evaluation)
TypeFn(parameters: NonEmptyList[ParameterType], returnType: Type)

// Compound types
TypeArray(source: SourceOrigin, element: Type)
TypeTuple(elements: List[TypeSpec])
TypeStruct(fields: List[(String, TypeSpec)])
Union(types: List[TypeSpec])             // Int | String
Intersection(types: List[TypeSpec])      // Readable & Writable
TypeApplication(base: TypeSpec, args: List[TypeSpec])

// Type schemes (polymorphism)
TypeScheme(vars: List[TypeVariable], bodyType: TypeSpec)  // ordered quantified variables
TypeVariable(name: String, resolvedId: Option[String])   // spelling and scoped binder identity
```

- **Function inputs** carry the evaluation mode on both `FnParam` and `ParameterType`.
  An unmarked input is eager. The marker in `=> ~x: String` precedes the ownership
  marker. In `Int -> => Bool -> Bool` it applies only to the second input. The result
  has no mode. Native declarations require eager inputs. The emitter rejects executable
  by-name parameters and calls until they are lowered to ordinary functions.
- **Type definitions**: `TypeDef`, `TypeAlias`, and `TypeStruct` are `ResolvableType` nodes with
  stable IDs; `Field` (struct fields) is also `Resolvable` and carries an ID.

### Error/invalid nodes

For error recovery and LSP support:

- **`InvalidExpression`**: Wraps unresolvable expressions
- **`UndefinedTypeError` / `AmbiguousTypeError`**: Retain failed type references, diagnostic
  roots, and matching candidates for ambiguity
- **`DuplicateMember`**: Marks duplicate declarations
- **`InvalidMember`**: Members with structural errors
- **`ParsingMemberError`**: Parse errors at member level
- **`ParseTermError`**: Expression-level parse errors
- **`ParseTypeError`**: Malformed type syntax, retaining source, failed text, and diagnostic roots

### Soft references and ResolvablesIndex

- All resolvable nodes (top-level declarations, struct fields, lambda parameters) carry stable IDs.
- `Ref`/`TypeRef` store those IDs (`resolvedId`/`candidateIds`) instead of object references.
- `Module.resolvables: ResolvablesIndex` maps IDs to the current AST nodes and is kept in sync as
  phases rewrite members. Consumers (LSP, codegen, printers) always reify through this index to get
  the latest node instance.

Binding IDs are readable allocation paths. Initial parameter IDs include the enclosing declaration,
ordinal lambda-scope segments, and parameter name. Anonymous and parameterless lambdas introduce
scopes as well. Generated locals add a `generated::<purpose>::<ordinal>` segment. Top-level
declaration and field IDs retain their declaration-based naming conventions. `DeclarationIds.declaration`
provides the shared declaration format used by definitions, references, and allocation owners.

`BindingIdSupply` carries allocation history immutably through `CompilerState` and allocating
rewrites. It reserves IDs from definitions in the AST, including definitions missing from a stale
index. Branch traversal and repeated PAP elaboration share that history. Removing a definition
does not make its ID available for reuse. IDs remain stable during a compilation; their spelling
is not a cross-compilation interface.

The path records allocation provenance. Updating or relocating an existing definition preserves
its ID; constructing a distinct binding allocates a fresh ID and matching references. `LocalBindings`
provides generated parameter/reference construction, and reports a construction error when asked
to reference an unassigned parameter. References retain `resolvedId` across definition updates.
Generated locals that replace an expression receive its source origin through `LocalBindings.local`.
Their references and expression wrappers carry `SourceOrigin.Derived`: diagnostics retain the
original span, while editor lookup
and semantic tokens do not mistake the generated reference for written syntax. Generated
parameter declarations and names remain synthetic.

`LocalBindings.bind` constructs an immediate application from an existing parameter, its value,
and a continuation body. It preserves the parameter's identity, annotations, and consuming flag.
The scope receives a `TypeFn` from the parameter's computed or declared input type to the body's
computed result type; the application retains that result type. Before type checking, missing
input or result information leaves the scope untyped for inference. Ownership temporaries and
witnesses, PAP payload bindings, and direct-lambda parameter wrappers share this construction.
Fully applied source-parameter wrappers carry `LambdaMeta.isInvocationParameter`. This preserves
their borrowing contract through the shared scope representation: an unmarked local binding
transfers ownership, while a marked nonconsuming source parameter borrows its argument.

`LocalBindings.sequence` allocates a discard parameter for a Unit-valued effect and runs the
continuation afterward. It preserves the continuation's result type and ascription. Ownership
cleanup and closure-invocation disarming use this operation; generated struct destructors use
`LocalBindings.cleanup` to sequence field destruction in declaration order and return Unit.

Nested allocation uses the prefix of the first assigned parameter as its scope anchor. For a
generated parameter, that anchor includes its generation purpose and ordinal. Re-entering the
same definition, including after relocation, yields the same anchor. This gives distinct generated
lambdas distinct provenance without changing the identities already attached to their parameters.

`SemanticStage` publishes fresh indexes at rewriting phase boundaries from initial ID assignment
onward. Phases that rebuild their own output index run directly; other rewrites use the shared
indexing wrapper. Validation-only phases retain their input index. Allocating phases seed ID
history from their input definitions and register new declaration IDs at construction. A phase
that looks up definitions during its own rewrite maintains its intermediate index; PAP
stabilization refreshes between iterations. Reindexing rebuilds ID-to-node mappings only. It does
not assign IDs, remap references, or refresh type information stored on reference nodes.

Editor navigation keeps its selection and recovery rules in `lsp.AstLookup`. It uses
`ast.queries.SourceQueries` for inclusive-start, exclusive-end span containment and positive
source coordinates. Hiding generated references, choosing the innermost node, and mapping a
constructor to its source struct remain editor decisions. Navigation also accepts the caret at
the end of a written name selected by an editor, while preferring a token under that caret.
Hover and source-span containment retain their exclusive-end semantics. Field-owner lookup uses
TypeQueries for resolved aliases, including cached chains and grouped types. When a reference lacks an indexed
declaration, the editor can recover the first module declaration with the source name; it guards
those recovered aliases against cycles. An indexed non-struct declaration does not fall through
to an unrelated same-name struct. Protocol reference expansion still uses the authoritative registry.

---

## 7. Parser architecture

The parser uses **FastParse** combinators.

### Whitespace handling

- **No significant indentation**: Whitespace is not syntactically meaningful
- **Custom whitespace handler** (`MmlWhitespace`):
  - Consumes spaces, tabs, newlines, carriage returns
  - Handles line comments starting with `//` (e.g., `// this is a comment`)
  - Preserves `/*` and `*/` tokens for doc comment parser

**Implementation**: State machine with two states:
- State 0: Normal whitespace consumption
- State 1: Inside line comment (consume until newline)

### Source boundaries

Source spans use `[start, end)` offsets: the start belongs to the node and the end is the
first position after its owned syntax. Trailing spaces and line comments do not extend
tokens or successful expressions. Whitespace between owned tokens belongs to the enclosing
span. The module covers the whole input, including leading and trailing trivia.

`tokenP(info)(token)` captures `Index ~~ token ~~ Index` and returns a parser-private
`ParsedToken` containing the value and its exact span. The caller handles leading whitespace;
the token itself must finish at its last character. This wrapper cannot correct a child
parser that already consumed trailing trivia. Native type tokens and closing brackets capture
their endpoints before whitespace-consuming validation.

Composite nodes use their final child's endpoint or an owned delimiter. Groups, tuples, and
lambdas include their closer. Member `let` spans include their semicolon; function and operator
binding spans cover their names, with separate body spans. Functions have distinct body and
declaration semicolons. A conditional includes its last clause's terminator, and its implicit
false branch is zero-width at that endpoint. Attached doc comments retain their own spans and
the existing declaration/parameter coverage rules.

References cover their written names or selection chains. Expression envelopes also cover
consumed annotations. `ParsedTerm` carries the term and syntax endpoint between ascription
parsing and expression-frame construction, including when an error node discards an annotation:

```text
item: Int // trailing comment
^^^^                         Ref
^^^^^^^^^                    Expr

( ): Int;
^^^                          ParseTermError for the empty tuple
^^^^^^^^                     Expr includes the consumed annotation
```

Only written annotations contribute to this endpoint; computed type metadata does not.
Editor reference-target traversal checks a written annotation by its own span, independently
of the reference's name span.
`pointP` reads the raw cursor. Its caller decides whether whitespace is skipped before that
capture, so it is suitable for missing-syntax positions and recovery boundaries, not for
reconstructing a successful child's endpoint.

Expression recovery separates the successful prefix end, scanner start, and scanner end.
It captures scanner start together with the scanner call after normal inter-parser whitespace.
A recovery error requires scanner progress beyond that start. For
`item: Int // comment\n @ bad  ;`, the successful expression ends after `Int`, the error starts
at `@`, and its failed text is exactly `@ bad  `. Scanner-owned malformed text keeps its
whitespace. Missing components can be zero-width; a closed malformed group owns its closing
delimiter. These rules preserve recovery progress while keeping successful spans precise.

### Expression parsing strategy

Expressions are parsed as **sequences of terms** that are later restructured by the `ExpressionRewriter` phase using precedence climbing.

**Example**:
```mml
let result = 1 + 2 * 3;
```
- **Parser output**: `Expr(terms = [Ref("1"), Ref("+"), Ref("2"), Ref("*"), Ref("3")])`
- **After ExpressionRewriter**: Properly nested `App` nodes respecting precedence

**Rationale**: This approach simplifies parsing and defers precedence handling to semantic analysis, enabling better error recovery and making operator precedence extensible.

### Commitment and recovery boundaries

The parameterized lambda arrow commits to its body. Parenthesized terms parse their base once,
followed by an optional field-selection chain. Parenthesized contents share
one comma-separated expression parser: one expression forms a group and multiple expressions
form a tuple. Ordinary and member-body variants supply their own expression parser, preserving
their distinct sequencing rules. The exact `()` token is Unit; a spaced empty form such as
`( )` produces the empty-tuple error.

References use the field-selection rule only when a field follows. Plain references retain
their ordinary term alternatives: lowercase names also belong to the operator grammar. This
preserves annotation ownership without repeating parenthesized subexpressions.

`NoCut` contains nested commitments within selectable terms, allowing grouped lambda values
without a field-selection suffix and malformed terms to reach enclosing expression recovery.
A sequence also contains cuts, so that a semicolon without an expression after it ends the
sequence. Each statement is parsed once.
Field selections retain their qualifier tree and final-field annotation; successful source
spans end at the owned closer or field name, independently of a following annotation.

`Recovery.scan` supplies context-aware synchronization for malformed fragments. Ordinary
anchors apply at delimiter depth zero; hard stops identify tokens excluded from the recovered
construct at every depth. Closed strings and comments mask anchors within their contents. Explicit
lexical-opener anchors can preserve a following declaration's doc comment. The scanner leaves
the anchor or enclosing delimiter unconsumed. Its FastParse adapter uses `NoWhitespace` to
consume exactly the recovered region; a caller that permits a zero-width result must consume
an introducer or boundary before repeating.

Type parsing receives a `TypeContext` describing the surrounding declaration, parameter,
field, alias, operator, group, or expression. A written colon commits locally to a type result;
`NoCut` contains that commitment so speculative lambda and operator alternatives remain
reachable. Missing or malformed fragments produce `ParseTypeError`, retaining an explicit
annotation and its exact source slice. Function types retain valid sibling atoms, and closed
groups retain their nested errors. Balanced malformed fragments become one failed type when
they end at an actual type or caller boundary. If balancing cannot establish that boundary,
hard stops preserve following parameters, fields, and declaration bodies. In expression
ascriptions, a closed malformed type group also preserves subsequent application terms.
Recovery does not introduce tuple-type syntax or invent type components.

Expression ascriptions permit valid following application terms. For ungrouped lambda
parameter types, a type arrow requires a complete valid following atom; otherwise the arrow
remains the lambda body separator. Operator result recovery preserves precedence and
associativity, including adjacent forms such as `60left`. Recovery leaves caller punctuation
and declaration/doc-comment boundaries unconsumed. Missing declaration punctuation remains
the responsibility of the enclosing declaration parser.

Local and member `let`/`fn` parsers commit after their boundary-checked keyword and recover
names, parameter lists, required punctuation, and body frames locally. A binding-header type
context permits a completed annotation before a missing `=`; the missing token becomes a
zero-width `ParseTermError`, leaving the body available for analysis. Failed parameter tails
preserve actual prefix parameters and stop at body punctuation even after an unmatched opener.

Expression frames preserve successfully parsed prefixes as nested `Expr` values followed by
`ParseTermError` nodes. After a nonempty malformed fragment, parsing can resume at a boundary-checked
`if`, whose recursive parser owns its clauses. ID assignment and reference resolution visit
retained children before semantic normalization creates unavailable-result wrappers. Recovery leaves enclosing
delimiters, conditional boundary keywords, and declaration-only introducers to their owners.
Repeated optional frames must advance; required empty frames are permitted only after their
owner consumed an introducer. Functions own separate body and declaration semicolons. Local
`let` and `fn` remain valid body terms, so a missing terminator before either is not treated as
an unambiguous declaration boundary.

Binding frames opt into recovery after a quote with no later closing quote: ordinary nesting
and anchors then apply to the remaining malformed text. This preserves a following declaration
after an unterminated native template. Closed strings, including multiline strings, remain
masked. A later quote can therefore conservatively extend a malformed fragment across lines;
recovery does not infer an intended line-based string boundary.

A complete function header retains its lambda and parameter scope when its body is malformed.
An incomplete header retains only a real nonempty parameter prefix, with its header error in
the body and no complete binding metadata or synthesized callable ascription. With no actual
parameter prefix, recovery preserves a failed named value without inventing a nullary lambda.
Malformed local names use the same synthetic statement application as ordinary sequencing,
retaining initializer/body and continuation without introducing a source-resolvable name.
Nameless local lets retain their written annotation on the statement argument, separately from
any annotation on its initializer. Ingest can therefore report both malformed annotations.
Nameless member errors retain the exact declaration text and subsequent members; their error
carrier does not contain analyzable initializer children.

Expression and member conditionals share clause parsing and lowering. Expression conditions
permit semicolon sequencing; member conditions exclude it. Both use ordinary expression bodies.
After `if`, `elif`, or `else`, local recovery retains missing or malformed components, including
zero-width errors at immediate boundaries and EOF. A missing `then` leaves all parsed terms in
the condition and inserts one true-branch boundary error, without guessing a condition/body split.

An explicit `else` contributes its written body. Without it, the final false branch is a zero-width
Unit expression at the conditional's end. The outer conditional carries Unit ascription and computed
type; nested `elif` conditionals carry only the computed type. Recovery preserves this lowering,
enclosing delimiters, and nested clause ownership. Conditional keywords are ordinary scanner
anchors, not hard stops through unmatched openers; an opaque unmatched delimiter can therefore
hide later clauses until EOF or a mismatched closer.

### Lambda and local-binding lowering

The parser emits `Lambda` terms in expression position.

#### Literal lambdas

Surface syntax:

```mml
{ x -> x + 1 }
~{ x -> mk_user x }
{ println "side effect" }
```

- `{ ... }` creates a borrow-capturing closure by default.
- `~{ ... }` creates a move-capturing closure.
- Parameterless lambdas are allowed.
- Lambda bodies are terminated by `;` or implicitly by the closing `}`.

#### Local `let`

Expression-local bindings are lowered directly to immediate lambda application:

```mml
let x = value;
rest
```

Conceptually:

```mml
({ x -> rest } value)
```

The parser builds this directly as `App(fn = Lambda(...), arg = value)`. Later phases treat that
shape as a scoped-binding lambda: an immediate application that extends the current scope rather
than a value-position lambda that needs closure materialization.

#### Local `fn`

Inner functions use the same scoped-binding lowering strategy:

```mml
fn helper(a: Int): Int = a + 1;;
helper 41
```

The bound value is a `Lambda`. When parameter and return annotations are available, the parser also
synthesizes a `TypeFn` ascription for the local binding. That keeps local `fn` and let-bound
lambdas on the same path in later phases. The assembled type has a derived source origin; editor
queries read the written parameter and result annotations from the lambda without emitting them twice.

The written result annotation also stays on the local lambda, independently of that
callable-type synthesis. Missing parameter annotations cannot erase the result annotation
or its source diagnostics; mirrored malformed annotations receive one ingest root.

#### Statement sequencing

Expression sequences are also lowered immediately by the parser using the same scoped-lambda model.

Surface syntax:

```mml
expr1;
expr2;
expr3
```

is lowered conceptually to nested immediate applications:

```mml
({ __stmt: Unit ->
   ({ __stmt: Unit ->
      expr3
    } expr2)
 } expr1)
```

The parser builds this shape directly with a synthetic `__stmt` parameter and nested
`App(fn = Lambda(...), arg = ...)` nodes. It is CPS-like in the narrow sense that each statement
runs before the rest of the expression continues. It uses the same AST as the rest of the compiler.

### Member parsing

Top-level module members are parsed independently:
- `fnKw` -> `Bnd` with `Lambda` body and `BindingMeta(kind=BindingKind.Function)`
- `opKw` -> `Bnd` with `Lambda` body and `BindingMeta(kind=BindingKind.Operator(...))`
- `letKw` -> `Bnd` (no meta for simple value bindings)
- `typeKw` -> `TypeDef` or `TypeAlias`
- `structKw` -> `TypeStruct`

An optional `inline` keyword before `fn` or `op` sets `BindingMeta.inlineHint = true`.
Codegen emits the LLVM `inlinehint` function attribute for these declarations.

### Struct constructor synthesis

Constructor `Bnd` nodes are generated by `ConstructorGenerator`, a semantic phase that runs
after `TypeResolver` and before `MemoryFunctionGenerator`. See Semantic Phase 4 below for
details.

- **Name**: `__mk_StructName` (stored in `BindingMeta.mangledName`). The struct's own name is
  kept in `BindingMeta.originalName` so `RefResolver` can match `User x y` to `__mk_User`.
- **Parameters**: One `FnParam` per struct field, preserving field names and type ascriptions.
- **Body**: A single `DataConstructor` term with the struct's return type. This marker tells
  codegen to emit struct assembly rather than compiling a regular function body.
- **Metadata**: `origin = BindingOrigin.Constructor`, arity derived from field count
  (Nullary/Unary/Binary/Nary), `precedence = Precedence.Function`.
- **Visibility**: Inherited from the struct definition.

The resulting `Bnd` wraps a `Lambda` (params + body) just like user-written functions, so
all downstream phases (RefResolver, TypeChecker, etc.) process it uniformly.

---

## 8. Stages and semantic pipeline

The compiler runs as a series of **stages**, each composed of timed **phases** that transform a
shared `CompilerState`. Stages:
- **IngestStage**: parse source, collect parser counters, and lift parse errors.
- **SemanticStage**: rewrite the AST and resolvables index through semantic phases.
- **CodegenStage**: validate, resolve target info, emit IR, and optionally build native artifacts.

`CompilerState` is the single threaded state that flows across all stages:

```scala
case class CompilerState(
  module:         Module,
  sourceInfo:     SourceInfo,
  config:         CompilerConfig,
  diagnostics:    DiagnosticStore,
  warnings:       Vector[CompilerWarning],
  timings:        Vector[Timing],
  counters:       Vector[Counter],
  entryPoint:     Option[String] = None,
  canEmitCode:    Boolean = false,
  llvmIr:         Option[String] = None,
  nativeResult:   Option[Int] = None,
  resolvedTriple: Option[String] = None,
  clangTarget:    Option[ClangTarget] = None,
  bindingIds:     BindingIdSupply = BindingIdSupply(),
  linkEntries:    List[LinkEntry] = Nil,
  protocols:      ProtocolRegistry = ProtocolRegistry.empty,
  checkedModule:  Option[Module] = None
)
```

Each phase takes a `CompilerState`, returns an updated `CompilerState`, and records timing through
`CompilerState.timePhase` / `timePhaseIO`.

`SemanticStage.rewrite` checks generic definitions alongside ordinary definitions, then runs
`FnMonomorphizer` before callable and ownership lowering. Failed generic modules retain their
checked diagnostics without sending abstract bodies into executable lowering. Specialization
adds concrete implementations while retaining checked top-level templates in the module and
local templates in its existing resolvables index. The immutable checked module preserves
source signatures for editor queries and native library validation.

The semantic stage injects the standard library and wires phases in this order:
0. **Stdlib injection** adds types, operators and functions with stable IDs under `stdlib::`.
   `CString` is an owned native byte pointer. `to_cstr` borrows a `String` and returns an
   allocated copy; its consuming `free_cstr` destructor binds to C's `free`. These use the
   ordinary native allocation and scope-destruction rules, including borrowed captures.
1. **DuplicateNameChecker**
2. **IdAssigner**
3. **TypeResolver**
4. **ConstructorGenerator**, followed by **ArrayMemory.destructors** for declared array types.
5. **MemoryFunctionGenerator**, followed by **StructCloneGenerator.register**.
6. **ProtocolChecker**, followed by **ArrayMemory.clones** for eligible array types.
7. **RefResolver**, followed by **StructCloneGenerator.generateBodies**.
8. **OperatorCoherence**
9. **ExpressionRewriter**
10. **Simplifier**
11. **CaptureAnalyzer**
12. **TypeChecker**, followed by **FnMonomorphizer**. **ArrayMemory.clones**
    registers Clone instances and members for eligible array types revealed by
    inference and specialization before the compiler saves the checked module for the editor. **ByNameElaborator** and
    capture refresh precede **ArrayMemory.destructors** for concrete array types.
13. **PartialApplicationElaborator**: binds supplied expressions in source order and constructs
    a typed residual lambda with explicit borrowed and transferred capture identities. Refreshes
    captures and callable flow until ownership also agrees for chained PAPs. Remaining parameters
    preserve their consuming flags. Callable origins retain the applied argument count before
    elaboration so staged PAPs inherit the source's remaining ownership contract. Supplied
    callable arguments propagate at every application stage, including before saturation.
    Complex qualifiers of destruction-requiring types become local bindings around their field's
    consumer. Their bindings propagate through arguments and local initializers; callable
    qualifiers run after supplied arguments. Branch-local bindings stay within their branch.
    Fresh qualifier bindings are indexed before a partial call's capture contracts are inferred.
    Partially applying a field borrows the captured aggregate's binding identity, including when
    the selected target is a static function; the field declaration ID is not a captured owner.
    `CaptureTransfers` identifies ownership sinks in source move-lambda bodies, including
    consuming calls, local moves, returns, and nested move captures. Capture stabilization
    propagates their call-once contract through enclosing lambdas and callable value flow.
    A chain ending in a partial stage binds each completed stage's returned callee to a local.
    The residual PAP retains that temporary through `LambdaMeta.retainedCaptures`.
    Ownership analysis classifies the capture from the binding's initializer: owned storage
    transfers into the PAP, while a non-owning result retains its borrow and escape checks.
    Analysis writes the resolved borrowed-capture IDs and clears the pending retention set.
    Call-boundary checks use the argument ownership established inside its lexical scope.
    Invocation transfers an owned callee only when it is call-once. Supplied operands run once
    in source order before completed callee stages, preserving the same effect order as fully
    applied chains.
    Bare references to parameterized functions use this same construction with no supplied
    arguments. Protocol selection has already identified an ordinary concrete binding, so named
    functions and selected protocol members share their forwarding lambdas and ownership rules.
    Nullary references and references in callee position remain direct references.
14. **ClosureMemoryFnGenerator**
15. **StructDestructorBodyGenerator**, followed by **ArrayMemory.resolveElements** to
    associate element clone and destructor targets with array operations.
16. **OwnershipAnalyzer**
17. **ClosureDestructorBodyGenerator**
18. **TailRecursionDetector**
19. **DestructionValidator**

---

### IngestStage: ParsingErrorChecker

**Purpose**: Report any parse errors that were recovered from during parsing.

**Behavior**:
- Scans module members for `ParsingMemberError` and `ParsingIdError` nodes, including nested modules
- Traverses binding expressions for recovered `ParseTermError` nodes, including lambda bodies and branches
- Traverses annotations, parameter types, aliases, fields, and nested type forms for `ParseTypeError`
- Converts them to semantic errors while preserving the original source, message, and failed code
- Runs first to report syntax errors immediately

**Errors reported**:
- `SemanticError.MemberErrorFound`
- `SemanticError.ParsingIdErrorFound`
- `SemanticError.ParseTermErrorFound`
- `SemanticError.ParseTypeErrorFound`

**AST rewrites**: Attach primary diagnostic IDs to recovered `ParseTermError` and
`ParseTypeError` nodes. This is a metadata-only rewrite: recovered syntax, source spans,
messages, and failed text remain intact. IDs are allocated after parsing, outside speculative
parser execution. A traversal-local identity memo gives mirrored annotation occurrences one
type-error root; separate equal occurrences remain separate diagnostics. Unchanged `TypeRef`
leaves retain their parser identity for accumulating type resolution.

---

### Semantic Phase 1: DuplicateNameChecker

**Purpose**: Detect and report duplicate declarations within a module.

**Behavior**:
- Groups declarations by `(name, kind)` key using `BindingMeta`:
  - Operators: grouped by `(originalName, arity)` - allows unary and binary with same symbol
  - Functions and bindings without meta: grouped together by name
- Allows **unary and binary operators** with the same name (e.g., unary `-` and binary `-`)
- Does not allow functions to have the same name as operators
- First occurrence is kept valid, duplicates are wrapped in `DuplicateMember` nodes
- Checks each lambda parameter list for **duplicate parameter names**, including nested and inline
  lambdas. Distinct nested scopes may shadow outer names.

**Errors reported**:
- `SemanticError.DuplicateName`

**AST rewrites**:
- Wraps duplicate members in `DuplicateMember` nodes
- Wraps members with duplicate parameters in `InvalidMember` nodes

---

### Semantic Phase 2: IdAssigner

Assigns missing IDs to user declarations and lambda parameters, preserving existing identities,
then seeds the resolvables index before any name or type resolution runs. Anonymous and
parameterless lambdas each introduce an ordinal scope path for nested allocation.

**Errors reported**: None

**AST rewrites**:
- Populates `id` fields for decls, params, and struct fields
- Seeds `Module.resolvables` with the freshly assigned IDs

---

### Semantic Phase 3: TypeResolver

**Purpose**: Resolve all `TypeRef` nodes to their type definitions.

**Behavior**:
- Builds a name-to-candidates map from type declarations, then visits every member and type
  position with an accumulating traversal. Independent failures retain separate diagnostics;
  valid sibling types retain their resolved IDs.
- Reuses the resolved result when parser annotation caches share the exact original reference
  instance. Separate reference occurrences remain separate even when structurally equal.
- Resolves compound types, type aliases, ascriptions, parameters, returns, and struct fields.
- Resolves concrete references in protocol signatures and instance headers/bodies while retaining
  the protocol's type-variable sources. Each protocol parameter receives a binder identity shared
  by its signatures. Each signature collects its other variables with the same binder collector
  used for functions. A second pass resolves instance bodies against their matched signatures so
  an instance can precede its protocol. `TypeTraversal` walks compound types for resolution,
  substitution, parser queries, and invalid-type detection.
- Collects function type parameters in first-appearance order through parameter types and then
  the result. Nested functions reuse enclosing binders and introduce only new variables.
  Body annotations, explicit type arguments, and `where` entries refer to this lexical scope;
  constraints also resolve their protocol references. Unknown variables receive diagnostics.
- Protocol and function `where` clauses share one resolver. Each clause permits one entry per
  type-variable binder; a repeated entry reports the second variable's location. Written entries
  retain diagnostic causes so prerequisite validation can reject invalid protocols and dependants.
- Parser-generated binding and statement lambdas carry `LambdaMeta.isBindingScope`; their
  annotations cannot introduce type variables. Initializers resolve before continuations so
  local-function signature caches reuse the function's variable identities without exporting
  them into its enclosing scope. Resolved variable identities survive repeated resolution.
- Generic function resolution supplies lexical variable identities to type checking and concrete
  instantiation. Phase-level tests retain focused coverage of resolution failures.
- Resolves cached conditional result types, including the synthetic `Unit` in no-`else` clauses,
  so cause analysis can distinguish resolved types from incomplete evidence before type checking.
- Completes alias metadata by following resolved declaration IDs with cycle detection, then
  refreshes the module index.

**Errors reported**:
- `SemanticError.UndefinedTypeRef` when no candidate matches
- `SemanticError.AmbiguousTypeRef` when several candidates match
- `SemanticError.UndefinedTypeVariable` for a variable outside its lexical scope
- `SemanticError.DuplicateConstraintVariable` for a repeated variable entry in one `where` clause
- `ProtocolError.UnknownProtocol` for an unknown constraint protocol
- `TypeError.RecursiveArrayAlias` for an alias that contains itself through an array
- `TypeError.ArrayInNativeStruct` for a native struct field that holds an array

**AST rewrites**:
- Populates `TypeRef.resolvedId` for one matching declaration.
- Uses `UndefinedTypeError` or `AmbiguousTypeError` for failed resolution, preserving the
  original reference, primary diagnostic ID, and ambiguous candidates where applicable.
- Computes `TypeAlias.typeSpec` from resolved alias chains.

---

### Semantic Phase 4: ConstructorGenerator

**Purpose**: Generate field constructors for user structs and native structs.

**Behavior**:
- Visits `TypeStruct` declarations and native struct definitions with fields.
- Inserts a `__mk_StructName` binding immediately after each eligible declaration.
- The generated `Bnd` contains a `Lambda` with one `FnParam` per field, a `DataConstructor`
  body, and `BindingMeta` with `kind = BindingKind.Constructor`.

**AST rewrites**:
- Inserts new constructor `Bnd` members into the module member list
- Updates `resolvables` index with new constructor IDs

---

### Semantic Phase 5: MemoryFunctionGenerator

**Purpose**: Generate memory helpers for user-defined structs with heap fields and rewrite
constructors so ownership transfer is visible in the callable signature.

**Behavior**:
- Scans module members for `TypeStruct` definitions that are heap types directly or transitively
  through their fields.
- Generates:
  - `__free_StructName(~s: StructName): Unit`
- Rewrites generated constructors so owned fields, including functions, become consuming while
  value-type fields stay borrowed.
- Leaves native heap types to the runtime / stdlib path.

**Why it runs here**:
- It needs resolved field types from `TypeResolver`.
- `RefResolver`, `TypeChecker`, and `OwnershipAnalyzer` must see the generated helpers and the
  rewritten consuming constructor parameters.

**AST rewrites**:
- Adds generated `__free_*` `Bnd` members to the module
- Rewrites constructor params to mark heap fields as consuming
- Extends the resolvables index with the synthetic helpers

Shared type queries live in `ast.queries` and accept AST nodes and explicit declaration indexes.
`TypeQueries` follows resolved aliases, single-type groups, and schemes while preserving nominal
declarations. It also exposes nominal display names separately from declaration lookup; unresolved
references do not fall back to short-name lookup. `NativeTypeQueries` reads native representations
and classifies pointer types; target layout and ABI lowering belong to codegen.
`TypeFailureQueries` finds explicit failed types through type structure and resolved declarations.
`TypeMemoryQueries` supplies destruction requirements, recursive struct-field properties, and
destructor names. Recursive heap queries track declaration IDs; these type properties do not
establish ownership of a particular value.

`ast.queries.MemoryFunctions` selects destructor bindings in the resolved declaration's owning
module. Explicit native destructors may also name an injected stdlib binding. Struct generation
can reference its own pending helpers; later phases require registered bindings. Missing native
field destructors accumulate diagnostics during generation. `DestructionTargets` shares registered
target lookup by type, closure-layout identity, or name. Name lookup prefers bindings marked as
destructors before considering other bindings; it preserves index iteration order within each group.

---

### Struct Clone registration and bodies

`StructCloneGenerator.register` adds eligible concrete Clone instance signatures after memory
function generation. ProtocolChecker registers them with native and source instances, using
ordinary duplicate detection. After lexical reference resolution, `generateBodies` supplies
bodies whose calls already carry registered member identities. All signatures exist before
nested clone bodies select members, so source declaration order does not affect lookup.

Fields copy scalar values or call the registered Clone member. Unsupported native types and
function-bearing structs do not receive generated instances. Native instances call named
`clone_*` bindings with explicit FFI symbols and allocating results. `semantic.CloneTargets`
selects concrete members through the shared protocol registry, treating missing or rejected
instances as unavailable. `CloneCalls` builds typed calls and reports unavailable duplication at
the operand. Generated bodies and internal ownership promotion share this selection; neither
constructs a helper name from a type name. Ownership analysis requires an owned result from
Clone implementations whose result type needs ownership tracking.

### Semantic Phase 6: ProtocolChecker

**Purpose**: Check instance members against protocol signatures and register their concrete bindings.

**Behavior**:
- Registers protocols before instances, independent of source declaration order.
- Validates the protocol prerequisite graph and stores prerequisite-first processing order and
  transitive implication in `ProtocolRegistry`. Rejected protocols retain their diagnostic causes.
- Resolves the instance's protocol name and checks uniqueness through `ProtocolRegistry`;
  aliases share an instance identity, while nominal declarations remain distinct.
- Rejects duplicate signatures, missing/extra/duplicate members, mismatched callable shapes,
  incompatible written types, changed consuming markers, and conflicting operator attributes.
- Records rejected declarations and their diagnostic roots separately from usable implementations,
  preserving duplicate detection without exposing incomplete instance bindings to candidate lookup.
- Uses `ast.TypeSubstitution` to replace the protocol parameter's resolved identity throughout
  each signature, including nested function types. Substitution is simultaneous, protects bound
  variables in nested schemes, and retains source and nominal-declaration evidence. Protocol
  selection also matches this identity rather than the variable's source spelling.
  Omitted annotations and attributes inherit the signature; written annotations remain source nodes.
- Moves each implementation Lambda into one ordinary module binding, preserving binding and
  parameter IDs and source origins. The instance retains `memberIds` for registry associations.
- After all instances have undergone member validation and lowering, checks each reserved
  instance's direct prerequisites for the same canonical concrete type. Prerequisite protocols
  are checked first, so accepted direct instances establish transitive validity without revisiting
  dependency chains. Unused instances receive the same declaration checks.
- Missing prerequisite instances produce errors at the dependent instance's protocol reference.
  Rejected prerequisites contribute their original diagnostic causes. Rejection combines member
  and prerequisite failures, reserves the instance's identity, and excludes its implementations
  from usable candidates. Written member-type resolution errors also disqualify the instance.
  Prerequisite checking retains lowered bodies for ordinary type checking, even when unused.
- Refreshes the index and stores the registry on `CompilerState`. Later phases check and execute
  the ordinary bindings; protocols themselves are not executable functions or value types.

**Errors reported**: `SemanticError.ProtocolErrorFound` carries a typed `ProtocolError` with
its source origin for both CLI and editor diagnostics.

---

### Semantic Phase 7: RefResolver

**Purpose**: Resolve `Ref` nodes to declarations or parameters using stable IDs.

**Behavior**:
- Uses `ProtocolRegistry.visibleCandidates` with lexical scopes, searching in this order:
  1. parameters currently in scope, including parser-lowered local scoped bindings
  2. ordinary module bindings and protocol signatures, excluding lowered instance bindings
- Populates `Ref.candidateIds` with all matching stable IDs.
- Sets `Ref.resolvedId` only for one ordinary declaration or parameter. Protocol signatures
  remain candidates even when only one matches; operand types select their concrete instance.
- Repeated resolution replaces both candidate IDs and the selected ID, clearing stale selections.
  A reference already bound to an array intrinsic by ID keeps its target.
- Accumulates all failed references alongside their rewritten nodes in one traversal.
- If no matches are found, preserves the reference in an `InvalidExpression` with the
  primary diagnostic ID. A failed callee stays inside the smallest enclosing application
  that can carry the invalid result; `Callee` remains `Ref | App | Lambda`.
- Resolves `FnTypeApp` into a reference carrying `explicitTypeArgs`. For a generic callee,
  leading type names in ordinary expression syntax can also supply explicit arguments.
  A name with a type ascription is a value expression. The checker validates its annotation.
  This also applies inside nested groups.
  Names resolving to types in the selected prefix denote type arguments, even when they also
  name constructors. A complete type-argument prefix leaves following constructor values intact;
  non-generic calls use ordinary value lookup.
  Local generic declarations and recursive references use their lexical binding IDs.

**Errors reported**:
- `SemanticError.UndefinedRef`

**AST rewrites**:
- Updates `Ref.candidateIds` and `Ref.resolvedId`
- Wraps unresolvable references in `InvalidExpression` nodes

---

### Semantic Phase 8: OperatorCoherence (`op-coherence`)

**Purpose**: Check that operator syntax is unambiguous before operand types are known.

Visible operators with the same source name and arity must agree on precedence and associativity.
The check includes free operators and protocol signatures, including unused signatures and those
without instances. Conflicts produce `ProtocolError.OperatorGroupingConflict` at the declaration.

`ast.queries.OperatorQueries` inspects operator candidates and returns `Absent`,
`Coherent`, or `Conflict`. Coherent results retain ordered declarations and complete grouping
attributes; conflicts retain declaration pairs. Both query analysis and module checking use the
same conflict accumulation, preserving declaration order. Queries neither construct AST nodes nor
emit diagnostics. Missing index entries and non-operator metadata are ignored during recovery.

The expression rewriter consumes these facts for prefix, postfix, and binary syntax.
Each rewriting decision analyzes each relevant arity once and reuses the result for selection
and conflict diagnostics. Narrowed references and application nodes are built by the rewriter.
It narrows candidates by arity while retaining all matching signatures. For example, unary and
binary `-` group differently, but two protocols' binary `+` signatures must describe the same tree.
A single ordinary binding can be selected immediately; signatures await type checking.
When grouping is refused, the rewriter retains the conflict's declaration identities and diagnostic
causes. A binary conflict does not invalidate a coherent unary use of the same symbol, and unrelated
malformed terms retain their own errors.

---

### Semantic Phase 9: ExpressionRewriter

**Purpose**: Restructure expressions using precedence climbing to build proper AST structure for
operators and function application.

**Algorithm**: Precedence climbing with support for:
1. Prefix operators (unary with right associativity)
2. Function application chains (left-associative juxtaposition)
3. Binary operators (with user-defined precedence)
4. Postfix operators (unary with left associativity)

**Function application as juxtaposition**:
Function application is treated as a high-precedence operation through juxtaposition.

**Example**: `f x y` is parsed as terms `[Ref("f"), Ref("x"), Ref("y")]` and rewritten to
`App(App(Ref("f"), x), y)`.

After group unwrapping, unannotated bare and parenthesized `Lambda` heads share direct-call lowering.
Supplied arguments bind left-to-right through unary immediate-lambda applications; missing
arguments leave a residual lambda. Remaining arguments continue through ordinary application
construction without lowering the head again. A zero-parameter lambda therefore reaches its
explicit `()` application without re-entering direct-call lowering.

Written annotations stay on the terms they describe; expression wrappers do not copy them.
A grouped value keeps its annotation on an expression around that value. When the value is
called, `App.calleeAscriptions` retains the annotations on the function being called, separately
from the application's result annotation. In `((make x): (Int -> Int)) y`, the constraint applies
to the result of `make x` before applying `y`. This preserves the application chain and argument
evaluation order. A lambda's own annotation still describes its return type.

An annotated direct lambda keeps its complete parameter list until type checking validates
the callable annotations. `DirectLambdaApplication` supplies the same scope lowering there,
preserving the checked types, parameter identities, and consuming flags.

**Nullary function handling**:
Nullary functions are called explicitly with `()`; value position keeps a reference:
```mml
fn get_value(): Int = 42;
let x = get_value ();
let f = get_value;
```

**Transformations**:
- `1 + 2 * 3` -> `App(App(Ref("+"), 1), App(App(Ref("*"), 2), 3))`
- `f x y` -> `App(App(Ref("f"), x), y)`
- `-5` -> `App(Ref("-"), 5)`

**Errors reported**:
- `SemanticError.InvalidExpression`
- `SemanticError.DanglingTerms`
- `SemanticError.InvalidExpressionFound`

**AST rewrites**:
- Transforms flat `Expr(terms)` into nested `App` structures
- Uses `OperatorQueries` facts to construct arity-narrowed references, preserving overloads
- Preserves references and complete application chains for type-directed selection;
  function-value forwarding lambdas are constructed by `PartialApplicationElaborator`
- Leaves nullary references untouched; explicit `()` remains an application
- Normalizes nested operands before local precedence rewriting. A failure retains those
  completed rewrites and valid siblings/continuations inside the preserved payload.
- Retains failed flat regions without inventing application or precedence structure.
  `InvalidExpressionFound` is consequential only when its own source roots are known.

---

### Semantic Phase 10: Simplifier

**Purpose**: Simplify AST structure by removing unnecessary nesting.

**Transformations**:
- **Unwrap unannotated single-term expressions**: `Expr([term])` -> `term`
- **Remove group wrappers**: `TermGroup(inner)` -> inner term
- **Flatten nested expressions**: Recursively simplify all subexpressions

**Examples**:
```scala
// Before: Expr([Expr([Expr([Ref("x")])])])
// After:  Ref("x")

// Before: TermGroup(Expr([Ref("x")]))
// After:  Ref("x")
```

**Behavior**:
- Recursively simplifies expressions, groups, applications, reference qualifiers, conditionals,
  and tuples; lambda bodies pass through this phase unchanged
- Preserves `Expr` wrapper for member bodies and conditional branches
- Preserves computed types and declared ascriptions when rebuilding expressions
- Keeps a grouped result annotation on an expression around the simplified value. For example,
  `(empty ()): Bool` supplies `Bool` to type checking; a grouped lambda's callable annotation
  stays separate from the lambda's own return annotation.
- Simplifies application callees through the exhaustive `Callee` type, preserving lambda heads
  and recursively simplifying application arguments and reference qualifiers
- Transfers a group's type ascription when its simplified contents remain an `Expr`

**AST rewrites**:
- Removes unnecessary `Expr` and `TermGroup` nesting
- Flattens AST for easier processing in later phases

---

### Semantic Phase 11: CaptureAnalyzer

**Purpose**: Compute free variables for every lambda scope and populate `Lambda.captures` for
value-position lambdas whose value may need to be materialized as a closure.

**Lambda forms**:
- Not every `Lambda` node is a value-position lambda.
- Parser-lowered scoped bindings, statement chains, and let-desugaring do produce
  `App(fn = Lambda(...), arg = ...)` nodes whose `Lambda` is a scoped-binding lambda: an
  immediate application that extends the current scope rather than a value-position lambda.
- User code can also produce `App(fn = Lambda(...), arg = ...)` directly through immediate lambda
  application, for example `{ x -> x + a } 1`.
- A `Lambda` in standalone value position is a value-position lambda and may require closure
  materialization.

**Behavior**:
- Runs after `RefResolver`, so capture discovery works from `resolvedId`s instead of raw names.
- Starts each module initializer with an empty local scope. Lambda parameters and
  scoped bindings introduce local IDs as the traversal enters their bodies.
- Collects:
  - **Direct captures**: refs in the lambda body that resolve to bindings from an enclosing local
    scope
  - **Propagated captures**: refs captured by nested lambdas that must also be carried by the
    enclosing lambda env
- Deduplicates captures by resolved ID and records them as `Capture.CapturedRef`.

**AST rewrites**:
- Rewrites nested lambda bodies where needed
- Populates `Lambda.captures`

---

### Semantic Phase 12: TypeChecker

**Purpose**: Validate member bodies, require parameter annotations where needed, and infer return
types when possible. Generic definitions and uses are checked before concrete instantiation.

**Two-phase flow**

1. **Lower mandatory ascriptions**
   - For `Bnd` with `BindingMeta` (functions/operators), copy each lambda parameter's `typeAsc`
     into `typeSpec` and do the same for the declaration's return type.
   - Missing parameter annotations raise `MissingParameterType` or
     `MissingOperatorParameterType`. Return types may be inferred, so no warning is emitted if they
     are omitted.

2. **Type-check members**
   - Each function/operator body (`Lambda`) is checked in the context of its parameters. If a
     return type was declared, the computed type must match unless the body is an `@metal:ffi` or
     `@metal:tpl` implementation.
     Otherwise, the return type is inferred from the body.
   - `Bnd` bindings without meta run through the same expression checker; their `typeSpec` mirrors
     the computed expression type. Explicit `typeAsc` entries are validated against the inferred
     result.

**Application checking**:
- Uses the complete enclosing `App` chain to select overloaded references. Later arguments and
  the expected result or remaining function type can determine the instance before an inner
  partial application is considered ambiguous.
- Probes independent argument types, then checks each candidate from the same input tree and
  diagnostic state. Rejected candidates cannot leave inferred lambda types or diagnostics in
  the selected result. Arguments, lambda results, local continuations, tuple elements, and
  ascribed expressions receive their available expected types.
- Retains independent operand failures and skips candidate trials that cannot repair them.
  A mixed pair such as `1.0 + 2` is not rechecked for every enclosing addition. Errors that an
  expected type can resolve, such as missing lambda-parameter evidence, remain provisional.
- Concrete protocol selection commits one applicable binding ID and callable type. Function values
  use the same selection with no supplied arguments; partial calls use the expected remaining type.
  Returning a callable preserves the boundary between the first invocation and the returned one.
- Callee checking preserves the `Callee` type. Inference and validation share callable lookup;
  references retain their resolved-declaration fallback and diagnostic names.
- Callable lookup, compatibility, and struct selection use `TypeQueries.canonical` to follow
  aliases, single-type groups, and schemes while preserving nominal types and detecting alias
  cycles. `TypeCompatibility` compares the same resolved identities used by protocol instance
  lookup and compares rigid type variables by binder ID. Function, tuple, and fixed-constructor
  application components follow the same comparison. Source type grouping remains in the AST.
  Generic inference preserves scheme binders at use boundaries before asking for callable shapes.
- Immediately applied lambdas check arguments first so local bindings can infer their types.
  A local binding initialized with a protocol reference or call can gather type evidence from
  its continuation. Calls already constrained to one concrete member skip this collection;
  ordinary continuation checking validates their uses. One structural pass follows resolved
  binding IDs through simple aliases, sequences, and conditional branches. Independently known
  call arguments, annotations, and
  known consumer parameter types constrain the same concrete member across all supported uses.
  Parentheses preserve the reference; shadowed and separately bound names retain distinct IDs.
  Shared protocol selection combines this evidence while checking the initializer and gives
  the binding a concrete type. For call initializers, signature inference and diagnostic alternatives
  include the supplied arguments before each later use's arguments. Concrete candidate checking
  validates those uses against the initializer's remaining type. Ordinary continuation checking
  validates every use.
  Candidate probes retain isolated diagnostics; no instance is chosen by registration count or order.
  This collection enters immediately applied unary lambda bodies, which extend the local scope.
  It does not enter stored or separately evaluated function bodies, cross module boundaries,
  or iterate unresolved binding dependencies. Conditional initializers do not collect continuation
  evidence. Insufficient, incompatible, missing-instance, and ambiguous selections
  remain distinct diagnostics. The selected binding stays monomorphic and resolves before
  callable lowering and ownership analysis.
- Ensures zero-argument functions in call position accept `Unit`.
- Nullary literal applications use the same function-type argument validation. Their emission
  evaluates the Unit argument before the body in the enclosing lexical scope, preserving
  conditional exit blocks without constructing a closure.
- Emits `TypeError.TypeMismatch`, `InvalidApplication`, `UndersaturatedApplication`, or
  `OversaturatedApplication` depending on the shape of the call.
- Protocol selection distinguishes missing instances, incompatible arguments, insufficient
  information, and multiple applicable members. Insufficient-information and ambiguity errors
  retain typed display alternatives, filtered by known constraints and applicable binding IDs.
  Their shared CLI/LSP message displays every remaining alternative;
  diagnostics do not perform another round of candidate checking or change selection.
  Local conflicts retain each required concrete type and the argument, annotation, or expected-use
  location that supplied it. Fixed-parameter mismatches remain separate from conflicting requirements
  on the protocol parameter. The conflict diagnostic points to the initializer and includes every
  retained requirement's use site. Each use requiring an unregistered implementation receives its
  own missing-instance diagnostic.
  Requirement collection preserves all-use inference and normalizes repeated source/type pairs once
  before presentation. Dependent unresolved-type reports remain visible at distinct written uses;
  a specific missing-instance report covers the generic unresolved type at that call.
  Concrete executable definitions contain no reference to an unselected protocol signature.
  Checked generic templates retain declared abstract selections for later instantiation.
- The parser retains the magnitude `2147483648` so `-2147483648` can be represented. Type checking
  folds that call only after selecting the built-in Int negation by binding identity. Other
  remaining out-of-range integer literals receive diagnostics at the literal's source span;
  a custom operator with the same name or type cannot trigger the fold.

**Generic definitions and uses**:

- Generic declarations publish a `TypeScheme` on their binding and lambda. Its ordered binders
  quantify the callable signature; local generic declarations retain the same information in
  their lexical binding context. A definition is checked even when unused. Its type variables
  remain rigid: a body cannot decide that a declared `'T` means `Int`. An omitted return
  annotation is inferred from the body under its declared requirements, independently of callers.
- `GenericInference` combines evidence from the complete application chain, callee annotations,
  and the expected result or remaining callable type. Explicit arguments supply every callee
  variable in declaration order; inferred arguments must have sufficient evidence for every
  variable. Repeated occurrences must agree. Function, tuple, and fixed-constructor application
  types are matched recursively.
- Each inference attempt gives the callee and each generic function argument fresh inference
  variables. Caller variables remain rigid. This lets `apply identity 1` determine the types of
  both `apply` and its `identity` argument while keeping repeated uses independent. Recursive
  calls similarly distinguish the definition's variables from those being solved at the call.
  The result maps the callee's original binder IDs to resolved types; temporary inference
  variables cannot escape into the typed AST. Argument expressions are then checked against
  the instantiated parameter types, including generic function values and contextual lambdas.
- A partial inference result can supply known input types to an unannotated callback. Its body
  then supplies result-type evidence for the enclosing call. Each retry adds a known argument
  type; incomplete callee variables never become callback parameter or result constraints.
  Probes keep their diagnostics and copied trees local. The completed substitution checks the
  original argument expressions.
- Declared `where` requirements form a lexical environment. A protocol operation on a rigid
  variable must match that variable's binder ID. The declared protocol supplies itself and its
  validated transitive prerequisites through `ProtocolRegistry.implies`; rejected protocols
  supply no evidence. Abstract member selection and generic-call checking share this query,
  without adding inherited clauses to the source constraint lists. Selection records the
  protocol signature ID, its substituted callable type, and `Ref.protocolType`. For a member
  with local binders, `GenericInference` solves the protocol type and local arguments together.
  Explicit arguments fix only the local binders. `Ref.typeArgs` retains their solutions in
  signature order. At concrete instantiation, `FnMonomorphizer` selects the instance binding
  and specializes its template. Calls with the same binding and arguments reuse that function.
  For overloaded members with different binder counts, a constructor name can be a type for
  one candidate and a value for another. Reference resolution retains the viable prefix lengths
  and constructor references. Each candidate receives its own arguments during selection.
  Concrete instances do not justify undeclared operations on an abstract variable. At a generic
  call, every requirement must be justified by the caller's declarations and their implications,
  or by an accepted concrete instance; rejected instance declarations supply no evidence. An array
  satisfies Clone when its elements copy by value or satisfy Clone. Local
  functions retain requirements on enclosing variables even when they introduce no type variables
  of their own.
  Prerequisites give no preference to same-named members. Ambiguity diagnostics include both
  concrete implementations and abstract signatures, using their instantiated callable types.
- Each checked generic reference retains its original function ID and ordered `Ref.typeArgs`,
  including references used as function values. These records and abstract protocol selections
  supply the identities and substitutions used by the monomorphizer. Type checking
  does not create executable specializations or enforce the changing-type recursion restriction.
- Reference resolution fixes explicit types when only one prefix length fits. For example,
  `identity Person` specializes the function for `Person`. When overloads admit different
  prefix lengths, type checking selects among the viable readings. Ascribed constructors
  and value aliases use ordinary value-argument inference.

**Additional rules**:
- A function or operator publishes its callable signature on both the declaration and
  lambda; parameter `typeSpec` entries hold the declared or inferred argument types, including
  rigid variables inside generic definitions.
- Acyclic dependencies are checked before their callers, including annotated callees.
  Recursive groups retain declared signatures for checking.
- Failed results receive targeted invalid wrappers with partial types for editor queries.
  Consequences reference proven source roots; an independent mismatch remains primary.
- Conditional inference may recheck both branches with an inferred expected type. It discards
  provisional branch trees and their diagnostic allocations together before rebuilding.
- Lambda literals participate in both top-down and bottom-up inference:
  - expected callable types seed missing parameter types
  - unresolved lambda params are inferred from body usage when possible
  - protocol calls share signature-evidence matching with ordinary member selection; in
    `{ x -> x + 1.0; }`, the Float operand supplies the type for `x`, including through a
    local alias or typed capture. Missing type evidence cannot be replaced by instance count,
    and an unresolved alternative prevents a premature parameter constraint
  - typed capture refs are written back into `Lambda.captures`
- Conditional guards must be `Bool`; both branches must agree on type or trigger
  `ConditionalBranchTypeMismatch`.
- Holes (`???`) use their own type annotation or the surrounding expected type; otherwise
  `UntypedHoleInBinding` is reported.
- Type errors use `SemanticError.TypeCheckingError`; protocol-selection errors use
  `SemanticError.ProtocolErrorFound`. Both accumulate in the phase state with source causes.

**Note on native implementations**:

Functions and operators with `@metal:ffi` or `@metal:tpl` bodies (containing `NativeImpl` nodes) expose native
signatures inside MML's type system. The type checker does not verify those bodies because the
implementation lives outside MML.

**Plain `@metal:ffi`**: The compiler generates forward declarations for native functions; the linker
resolves them against the runtime or external libraries.

**`@metal:tpl["..."]`**: Codegen expands templates at direct call sites. Public template
functions also emit exported definitions with their declared signatures and rendered template
bodies. Function values use closure entries with an environment parameter and a rendered
template body. Templates do not produce external declarations; external symbols referenced
inside them require their own declarations. See "Native Templates" in the Code Generation
section below.

---

### FnMonomorphizer (after TypeChecker)

**Purpose**: Add concrete implementations of checked generic functions and redirect executable
uses to them before partial-application, closure, and ownership lowering.

The pass keeps top-level templates in a definition map and local templates in their lexical
scope. Uses carry the source function identity and ordered type arguments from type checking.
`FnInstanceKey` compares canonical type identities, including enclosing substitutions for
local functions. Aliases and source spelling do not create distinct instances.

An instance is reserved before its body is expanded. Matching uses reuse its definition.
`FnInstantiationDependencies` records both calls and function-value dependencies, including
edges to cached instances. Adding an edge checks its ancestors and descendants for a path
that revisits one source function at different substitutions. Same-substitution recursion
terminates through the reserved instance; changing-type recursion retains the dependency
references for a diagnostic.

Instantiation substitutes type metadata, selects concrete constrained protocol members, and
allocates fresh definition identities with `BindingIds`. References, parameters, and capture
metadata follow those identities. Local instances are bound at their source declaration, so
their captures remain in lexical scope. Recursive local initializers and their continuations
share the same fresh local binding identity. The index is refreshed after instantiation;
captures are recomputed on executable members before ordinary callable lowering.

Top-level checked templates remain module members. A local template retains its source binding
ID, name, type, and checked lambda as a binding in `ResolvablesIndex`; its lexical runtime site
contains only the concrete instances. Index refreshes retain those templates and their parameters,
while replacing ordinary entries with the current nodes. This retains generic declarations,
including unused bodies, in the executable index.

`SemanticStage` partitions the member list for concrete lowering and restores the unchanged
templates afterward. LLVM emission likewise selects executable members. Ownership return
analysis excludes templates when scanning the index. Templates do not allocate closures or
produce emitted functions.

A specialized `Ref` retains the written identity in `sourceId`. The compiler keeps
the specialized module and its index in `CompilerState.checkedModule` before
erasing evaluation modes. Editor queries use the written declarations for hover,
navigation and semantic tokens. Native library validation checks public concrete
definitions, including specializations, and excludes foreign imports. It follows
aliases and aggregate fields by declaration ID to find nested by-name inputs
without expanding recursive aliases indefinitely.

### ByNameElaborator

Type checking uses the value type of each input. Callable compatibility, generic
inference, specialization keys and protocol selection also compare evaluation modes.
An instance must match the mode of every protocol parameter.

After specialization, `ByNameElaborator` rewrites concrete members against their
original index. An input `=> x: T` becomes a borrowed `Unit -> T` parameter with the
same ID. A value read becomes `x ()` at the original use site, including when the
result itself is called. Each application consults the first remaining input of
the checked callee. For a by-name input, a whole by-name reference forwards its
function unchanged. Other expressions become the body of a nullary lambda.
The pass lowers nested signatures as well as parameter declarations.

The compiler refreshes the index and captures before partial-application elaboration.
A direct partial application borrows the wrapper even for `=> ~x`. Ownership checks
apply to each result. An inline borrowing argument can run synchronously inside an
optimized loop, but a loop back edge cannot retain an iteration-local borrow.

The standard `and` and `or` operators use conditional bodies with a by-name second
input. Both use ordinary application and closure emission. The emitter rejects a
surviving by-name declaration or argument contract.

---

### Semantic Phase 14: ClosureMemoryFnGenerator

**Purpose**: Synthesize closure-environment layouts and free helpers for capturing lambdas.

**Behavior**:
- Runs after capture and type information are available.
- For every usable capturing lambda, synthesizes a private env struct named `__closure_env_N`.
- Tags the corresponding `Lambda` with the layout's declaration ID in `LambdaMeta.envLayoutId`.
- Registers a specific `__free___closure_env_N` helper for each move environment.
- Registers `__free_closure` once per module, including modules with only consuming function
  parameters and no locally declared move closure.
- Both helper signatures are `RawPtr -> Unit`. The phase publishes the generated layouts and
  helper definitions in its refreshed `Module.resolvables`.

**Environment layout**:
- **Borrow closures** (`{ ... }`):
  - env contains capture fields only
  - no destructor field is stored
  - codegen later stack-allocates the env with `alloca`
- **Move closures** (`~{ ... }`, `fn ~name(...)`):
  - env field `0` is `__dtor: RawPtr`
  - remaining fields are captures
  - codegen later heap-allocates the env with `malloc` and stores the destructor pointer

**Captured literals**:
- `Capture.CapturedLiteral` entries survive this phase so codegen can clone captured heap literals
  or other non-owned values before storing them into move environments.

**AST rewrites**:
- Appends generated env `TypeStruct` members
- Appends generated closure free helpers
- Rewrites lambdas with `LambdaMeta.envLayoutId`; ownership rewriting preserves this identity.
- Extends the resolvables index with the synthetic types and functions

---

### Semantic Phase 15: StructDestructorBodyGenerator

Function-bearing structs require destruction and consuming constructor parameters. They do not
receive clone helpers, including through nested fields. After closure helper registration and
indexing, this phase builds typed field cleanup in declaration order, using universal closure
dispatch for function fields and registered native or struct destructors for other owned fields.
Missing destruction targets accumulate compiler errors.

### Semantic Phase 16: OwnershipAnalyzer

**Purpose**: Track ownership and insert native/struct free calls or `DestroyClosure` operations.

Ownership scopes key bindings and move sites by resolved ID. Moving an owned outer value into
a closure transfers its cleanup obligation even when an earlier parameter has the same name.
Borrowing leaves cleanup with the owner. Function returns and module initializers both check
whether a closure would outlive its borrowed environment. A module keeps an owned result
alive across initializer cleanup, including when the result passes through a local binding.

**Expression contract**: A normalized `Expr` contains exactly one term. Calls and operators
form application trees; bindings and statement sequences use immediate lambda applications.
Ownership operations inspect that single result term, unwrapping groups and nested expressions
only when they also contain one term.

Empty or multi-term expressions retain syntax from failed normalization. They have no available
result and cannot establish ownership through allocation, cloning, consumption, or aliases.
Ownership analysis preserves their terms, order, source information, and type annotations while
visiting children for independent diagnostics. This traversal does not assign sequencing semantics
to a flat term list. Each malformed expression receives an ownership-phase `InvalidExpression`
diagnostic. The immediate malformed payload of an `InvalidExpression` retains a shape diagnostic
as a consequence only when the wrapper supplies valid source roots. Unknown causes and nested
independent shape errors remain primary. Valid child applications and independent continuations still receive ownership
analysis, including use-after-move checks.

After collecting ownership diagnostics, the analyzer links a borrowed-capture consequence when
lexical initializer flow proves that every possible supplying call has a reported invalid
return. The primary return error remains. Observed arguments of independently checked function
parameters do not establish this proof. Borrowing parameters of immediate invocations also
stop the proof, since their borrow contract holds independently of the supplied value.
Lexical result flow through immediately applied scopes preserves the proof; unknown
alternatives retain their diagnostics.
Generated references to staged callable results, PAP arguments, and ownership temporaries
retain their replaced expression's location through the shared local-binding constructor.
Use-after-move diagnostics distinguish the current use, moved-owner identity, and move site.
Field aliases and borrowed dependencies share move-evidence resolution. Repeated evidence for
one owner at one use produces one diagnostic; distinct uses and owners remain distinct.
A dependency with its own reported invalid use links downstream reports to that primary ID.
Raw reports remain in the diagnostic store. Presentation retains consequences at distinct written
uses and hides generated recovery noise and repeated reports for the same failure at one use.
CLI and LSP diagnostics use the explicit current-use origin.

**Call stages**: `ast.queries.ApplicationQueries` reads left-associated application chains in
argument order and reads canonical callee signatures. A callee node's type takes precedence over
its indexed declaration type; missing node metadata permits declaration fallback. Semantic and
codegen consumers share this structural query without moving value-flow analysis into the AST
package. `CallStages` partitions a typed application chain at each invocation boundary.
Each stage retains its callee, supplied application nodes, signature, result, and completion
state. Typed application arity is distinct from source parameters: a nullary callable consumes
one Unit expression without binding a parameter. Unavailable operands cannot establish a
completed invocation. Stage structure depends on the AST, types, and value availability, not
on ownership decisions. Availability and completed-invocation decisions stay in CallStages.

`CallableValues` uses these boundaries for origin resolution and argument propagation,
including partially supplied and returned callables. Observed argument flow remains separate
from complete lexical proofs. `CaptureTransfers` visits evaluated qualifiers and completed
immediate bodies, retaining returned alias identities without executing uncalled lambda bodies.
Parameter alternatives must agree before they authorize consuming arguments. A known target
beside an unresolved alternative cannot supply a parameter contract; it remains available for
flow propagation. A complete lexical proof can resolve conservative cycles in observed flow.
For parameter contracts and the known targets of a function value, a recursive forwarding edge
refers back to the same binding's incoming sources. The cycle closes when those sources establish
callable origins; unknown incoming alternatives and cycles without a concrete source remain
unresolved. Reading an element or a constructor's field passes a value along. The result of a
call interrupts forwarding because it may differ from the call's operands.
This cycle handling does not turn observed callers into lexical invocation proofs.
Entirely unknown targets retain the default non-consuming argument behavior.
Return contracts, allocation detection, and static-result proofs describe the final completed
invocation.

Ownership analysis evaluates a chain's supplied arguments once in source order, then binds
intermediate callable results in caller scope. Each stage uses its own parameter contracts.
Materialized arguments retain their completed ownership checks; their generated references
transfer those established obligations without repeating validation or cloning. Local callable
aliases extend lexical evidence without rerunning observed-flow propagation. Immediate bodies
retain caller-scope moves and cleanup. Retained argument temporaries die after the chain;
temporaries transferred into an immediate parameter relinquish their prepared cleanup.
Consumed environments and payloads each keep one cleanup owner.

Fully applied source-lambda parameters retain their declared consuming flags. A nonconsuming
parameter borrows even an allocated argument; caller-owned temporary cleanup retains the
argument's ownership witness and destructor identity. Borrowing does not transfer captures,
authorize consuming uses, or permit a parameter to escape through a heap return. Return and
static-result proofs preserve this parameter boundary. A borrow must remain valid through the
body and later argument evaluations, including when the body does not read the borrowed value.
Ordinary local bindings and supplied prefixes of partial applications retain their transfer
behavior. These rules do not alter evaluation order or introduce closure environments for
immediate bodies.

**Ownership states**:
- `Owned` - Caller owns the value, must free at scope end
- `Mixed(witness, nonOwning)` - A resolved Boolean reference selects whether this binding owns
  storage; the other alternatives retain their literal, global, borrowed, or resource-free origin
- `Moved` - Ownership transferred, caller must not use
- `Borrowed` - Lent to callee, caller retains ownership
- `Literal` - Compile-time/static value, never freed
- `Global` - Module-level binding with static lifetime; borrow-only in local scopes

**Behavior**:

1. **Allocation detection**: Identifies allocating results via:
   - `NativeImpl.memEffect = Alloc` or `ArrayOp.returnsOwnedArray`
   - intramodule fixed-point `ReturnContract` analysis for user functions returning heap values
   - struct constructors, by resolving the callee and checking for a `DataConstructor` body
   - move-capturing closures with non-empty `captures`, because their env allocation is owned

2. **Free insertion**: Uses CPS-style AST rewriting at scope end:
   ```
   let x = alloc(); body  ->  let x = alloc(); let __r = body; __free_T x; __r
   ```

   Owned closures and PAPs share an early-cleanup placement helper. `StorageOnlyDestruction`
   proves that their destructors only release storage, using resolved stdlib deallocator IDs,
   generated struct fields, and complete lexical callable origins for owned captures. Unknown
   native destructors, unresolved alternatives, and cycles fail the proof. Closure destructor
   bodies are completed later and are not evidence for this analysis.

   Placement follows lexical bindings and conditional paths. Before a terminal call, generated
   local bindings evaluate every argument once in source order. The callee and retained argument
   values must not share backing storage with the owner through captures, initializer aliases,
   field aliases, or transitive borrow dependencies. This includes aliases created before a
   payload moves into a closure. Scalar results may be computed by borrowing the owner during
   argument evaluation. Cleanup then precedes the call, preserving its typed application spine. Paths
   that cannot release early retain scope-end cleanup; ownership witnesses and move decisions
   remain attached to their original obligations. Branch reconciliation uses the same placement.
   Lifetime independence requires a resolved primitive value without pointers or ownership
   annotations. Pointer and aggregate results retain initializer dependencies even when they
   need no destructor. Traversal preserves existing borrow edges, including parameters of
   immediately invoked lambdas, while adding dependencies for lexical aliases. Storage overlap
   uses resolved lexical identities; shared function or field declarations do not identify an
   allocation. The released-storage set follows callable result aliases and owned captures.
   A factory callee or a borrowed capture does not become owned by the returned environment.
   Proven non-capturing functions have no environment storage to release.

3. **Expression temporaries**: Calls with allocating arguments analyze each operand once,
   threading ownership moves in source order. Synthetic bindings preserve that evaluation order;
   generated wrappers are not analyzed again. Unconsumed allocating temporaries are destroyed
   after the call, while consumed arguments belong to the callee:
   ```
   f (alloc())  ->  let __tmp = alloc(); let __r = f __tmp; __free_T __tmp; __r
   ```

   Call arguments retain their parameter contracts and allocation types in named records.
   Reference validation at the call boundary also checks earlier borrows against later moves.
   A mixed conditional argument carries the selected value and ownership witness together;
   predicates run once in their original scopes. Its temporary destructor runs only when that
   result owns storage.
   Consuming conditional arguments transfer owned sources branch by branch, reject borrowed
   and global-backed sources, and clone literal branches through the registered clone contract.
   A temporary and its destructor operand use the same type.

4. **Mixed ownership conditionals**: A binding owns storage unconditionally only in `Owned`.
   `Mixed` retains both its resolved witness and the origins of its non-owning alternatives.
   Rebinding moves the complete cleanup obligation, including type, binding identity, witness,
   destructor target, and borrow dependencies. It does not clone the selected value.

   Result analysis uses four requirements. `Preserve` inspects the result without taking
   ownership. `Rebind` transfers its obligation to a local. `StoreGlobal` retains an owned
   result for the module and accepts static alternatives unchanged. It applies to both
   branches of an initializer. `Owned` establishes ownership at a consuming argument or
   return boundary. It rejects borrowed and global-backed alternatives and uses the
   registered clone helper for literal alternatives. Binding evidence
   retains non-owning origins across aliases even when there is no ownership witness. Field
   projections retain global provenance and borrow dependencies. Static helper-result proofs
   use resolved global identities and require evidence for every possible result. Move captures
   and consuming PAP payloads apply the same global-transfer rejection.

   A rebind destination retains the identities of owners that must remain borrowed. Direct
   aliases and unconditional scoped results transfer; conditional initializer branches and
   borrowing-call temporaries retain owners already present on entry. Newly created scoped results
   transfer into the destination. This identity set stays fixed through nested scopes and
   branches, so a fresh local cannot be
   mistaken for an inherited borrow.

   `YieldOwnership` and `BindOwnership` transport the selected result out of nested lexical
   scopes. In the following compiler notation, both branches share one continuation:
   ```
   let s = if c then alloc() else "lit"
   ->
   BindOwnership(s, owns_s,
     if c then YieldOwnership(alloc(), true) else YieldOwnership("lit", false),
     body)
   ```

   The value parameter keeps its binding identity; `LocalBindings` allocates a fresh identity
   for the witness. Initializers, branch-local bindings, and predicates stay in their source
   scopes. Cleanup wrappers save both results before destroying unrelated locals at their
   original scope exit. A borrow of an owner destroyed there cannot escape with the result.

   When one branch transfers an existing obligation, the other branch destroys what it retains
   before the merge. A result cannot borrow an owner destroyed on its branch.
   Mixed cleanup uses the original ownership witness, so a static or borrowed
   alternative is never freed. The merged scope marks the transferred binding unavailable.

   **Closure cleanup.** Ownership witnesses and transfer decisions determine whether cleanup
   is needed. `DestroyClosure` carries the typed function operand and resolved helper target.
   Known local environments use their specific helper; returned values and consuming function
   parameters use universal dispatch. The universal helper guards null environments so resource-free
   function values are safe. A non-null environment alone does not establish ownership: borrowed
   closures have environments too, and receive no owning cleanup.
   Direct invocation of a mixed call-once value permits a resource-free alternative when no
   borrow dependency remains. Invocation consumes the binding and uses universal cleanup on
   both paths; the null environment needs no destruction.

5. **Return escape**: `ReturnContract.Unowned` and `ReturnContract.Owned(type)` describe a
   callable's result promise separately from local ownership evidence. Result flow follows
   aliases, conditionals, and scoped results; incidental allocations do not make a static result
   owned. An owning contract requires each result path to supply ownership. Owned results move;
   permitted static results use the type's clone helper, including named mixed results whose
   witness chooses the path. Borrowed results and missing clone contracts produce diagnostics.
   Cleanup releases retained locals on each path and skips the returned obligation. The caller
   receives an ordinary owned value; no ownership witness crosses the function boundary.
   Literal provenance through helper calls requires proof of every terminating result path,
   with lexical identities for aliases and a path-local recursion guard. An unowned contract
   alone does not establish that proof; native results, borrowed formals, and unknown callees
   remain unavailable for promotion. Complete callable targets come from lexical definitions;
   arguments observed at other call sites cannot close an unknown function parameter.
   The proof uses the shared callable traversal through aliases and constructor fields, requiring
   every alternative to resolve rather than accepting only the known subset.
   Supplied arguments retain their caller's binding and cycle contexts, so separate nested calls
   to the same helper do not look recursive when the proof follows an argument into its caller.

6. **Constructor ownership**: When calling a constructor with consuming parameters, literal
   arguments use the type's clone helper when available. Global-backed values require explicit
   copies. Borrowed references and field projections cannot supply ownership. Owned values move
   in directly without cloning:
   ```
   let name = make_name();  // owned
   let u = User name 30;    // name moves in, no clone
   let v = User "Alice" 30; // "Alice" auto-cloned (literal -> consuming param)
   ```

7. **Closure capture validation**:
   - Borrowed heap bindings cannot be captured into **move** closures.
   - An ordinary move closure can capture a mixed owned/literal binding. A
     `CapturedConditional` entry moves the owned alternative and clones only the literal
     alternative at closure creation. Its resolved witness must be available there; invocation
     and environment destruction see a fully owned payload.
   - Borrow closures may borrow owned, borrowed, literal, or global bindings. The restriction is on
     escape and ownership transfer, not on borrowing itself.
   - Already-moved heap bindings cannot be captured.
   - Returning a borrow-capturing closure is rejected; escaping closures must be explicit move
     closures (`~{ ... }` / `fn ~name(...)`).
   - Borrowed values passed to consuming params get a dedicated diagnostic.
   - A move lambda that transfers an owned capture consumes its environment on invocation.
     Its entry disarms the environment destructor, and the invocation owns and cleans up all
     non-borrowed captures. An uncalled lambda retains its full environment destructor.
   - A stored consuming PAP argument must already supply ownership on every path. Mixed
     owned/static inputs are rejected at that boundary; PAP creation does not implicitly clone
     them. An owning return or ordinary move capture can establish ownership before PAP storage.

Field projections retain the root binding ID and field IDs. Callable value flow follows struct
constructor arguments, aliases, and returned aggregates to preserve invocation contracts. A
call that transfers a field's PAP payload records that projection as consumed while retaining
the aggregate's cleanup obligation. Aliases and conditional branches share the consumed-field
state; sibling fields remain available. Field borrows cannot satisfy ownership sinks or returns.
Local cleanup rejects a result borrowing an owner destroyed by that scope. This also applies to
temporary qualifier owners inside conditional branches. A mixed owned/borrowed qualifier can
lend a field but cannot authorize a call that consumes its payload; such a call requires an
unconditionally owned aggregate.
Borrow dependencies retain local alias identities across nested scope results so cleanup checks
can still reach the root owner. Owning and mixed initializers transfer their complete result
obligation, including when a nested scope returns an outer binding.
Conditional merges retain both branches' borrow dependencies by resolved binding identity,
including branch-local aliases. This preserves the path to an owner for enclosing cleanup and
use-after-move checks without exporting the branches' local ownership bindings.

**Errors reported**:
- `UseAfterMove`
- `ConsumingParamNotLastUse`
- `BorrowedValuePassedToConsumingParam`
- `ConditionalOwnershipMismatch`
- `BorrowEscapeViaReturn`
- `CapturedBorrowedHeapBinding`
- `CapturedMovedHeapBinding`
- `BorrowClosureEscapeViaReturn`

---

### Semantic Phase 17: ClosureDestructorBodyGenerator

`ClosureDestructorBodyGenerator` fills environment field cleanup entries using the
ownership-analyzed captures. `Capture.OwnedClosure` records a transferred function capture and
its destructor target. Native and struct captures use their registered destructors. Scalars and
borrowed function captures have no cleanup entry. Field cleanup follows layout order, with
storage release handled last by the intrinsic. `CapturedConditional` payloads receive ordinary
owning cleanup because creation establishes ownership before storing them in the environment.

Lambda metadata and destruction nodes refer to the same layout declaration ID. Semantic cleanup
and physical layout planning share `ClosureEnvironments`, which resolves these IDs through the
symbol index and checks capture counts and conflicting metadata. Repeated occurrences of a layout
must agree on captures, move ownership, and partial-application status. Invalid associations
accumulate diagnostics before cleanup is constructed. Move environments share one header-size
rule for capture pairing, shape validation, and physical layout. Destructor completion reports
missing owners separately from references to borrowed environments. Generated names label emitted
symbols; they do not identify a lambda's environment. Ownership and codegen resolve an environment's
destructor through the layout ID recorded in its typed destruction body.

Each generator is a separate phase file with a `rewriteModule` entry point. Shared construction
of typed destructor bodies lives in `ClosureDestructorAst`; neither phase calls the other.

---

### Semantic Phase 18: TailRecursionDetector

**Purpose**: Mark top-level and let-bound lambdas that can use the loopified tail-recursive codegen
path.

**Behavior**:
- Detects self-recursion for top-level function bodies represented as `Lambda`s.
- Traverses nested lambda bodies, application arguments, and conditional branches to find
  recursive local lambdas, retaining their resolved binding identities.
- Runs after ownership cleanup is placed. Proven storage-only closure cleanup can precede a
  terminal call and expose tail recursion. A recursive call with destruction still in its
  continuation uses ordinary recursion, preserving the order of effects.
- Traverses ownership initializers and bodies. Only `BindOwnership.body` can continue a tail
  position; `YieldOwnership.value` still has a witness to evaluate afterward.
- Writes `LambdaMeta.isTailRecursive = true` when the body qualifies.

**AST rewrites**:
- Rewrites lambda metadata and any nested let-bound lambda bodies updated during traversal.

Loopified codegen retains each local binding parameter when compiling statements before a
tail call. Local lambda values use the same recursive-binding setup as ordinary scoped
bindings. Calls that remain ordinary recursion use the local closure entry and its environment.
Borrow-closure storage on a loopified path is allocated in the function entry block with named
LLVM registers; capture stores stay at the closure's creation point on each iteration.
Calls may borrow an iteration-local closure synchronously;
ownership analysis rejects callee escape, while loopification rejects carrying the closure
itself across a back edge.

Recursive-call arguments all execute, including Unit expressions. Unit parameters retain
source-level scope bindings but have no LLVM operands or PHIs. Back-edge predecessors use
the final evaluation block, including blocks introduced by trailing Unit arguments. The
emitter does not relocate destruction and `--no-tco` disables loopification.

---

### Semantic Phase 19: DestructionValidator

The pass accumulates compiler errors for malformed destruction operations after the final index
rebuild. It checks result and operand types, operand references, target signatures, layout and
field identities, unique field cleanup entries, and layout order. Every heap field must have a
registered destructor and a matching cleanup entry; missing registrations accumulate errors.

Type comparisons follow resolved aliases and unwrap single-type groups. Function parameters and
return types are compared recursively, so `Int` and `Int32` are compatible inside function types,
and a destructor may return an alias of `Unit`. Named types retain their resolved declaration
identities: separate native declarations remain distinct even when their LLVM representations match.

Expression codegen lowers the validated operations with the normal target ABI.

---

## 9. Standard library injection

`SemanticStage` calls three injectors in
[`semantic.stdlib`](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib)
before duplicate-name checking. The compiler constructs these declarations directly.
[`prelude.mml`](../../modules/mmlc-lib/src/main/resources/prelude.mml) is a reference listing.

1. `injectBasicTypes` in `Types.scala` adds native types and aliases.
2. `injectStandardOperators` in `Operators.scala` adds `Num` and the free integer and
   Boolean operators.
3. `injectCommonFunctions` in `CommonFunctions.scala` adds runtime functions, wrapper
   operators and the named conversions from `NumericConverters.scala` and
   `StringConverters.scala`. It then injects the string conversion protocols from
   `StringConverters.scala`, `FloatingPointMath` from `Math.scala` and `Clone` from
   `Clones.scala`.

`ProtocolBuilders.scala` assigns protocol and signature IDs under `stdlib::protocol::`
and instance IDs under `stdlib::instance::`. The ownership phases use
`semantic.CloneTargets` to look up Clone members in the protocol registry.

### Injected types

```scala
// Native type definitions with LLVM mappings
Int64, Int32, Int16, Int8      // i64, i32, i16, i8
Float, Double                  // float, double
Bool                           // i1
Char                           // i8
SizeT                          // i64
Unit                           // void
CharPtr                        // i8*
FloatPtr                       // float*
DoublePtr                      // double*
String                         // Struct: { length: Int32, data: CharPtr }
Buffer                         // Opaque pointer (i8*)
Rng                            // Opaque pointer (i8*)

// Type aliases
Int   -> Int32
Byte  -> Int8
Word  -> Int8
```

The parser recognizes `Array` as a built-in type constructor with one element type.
The compiler injects its operations. The private runtime representation holds an
`Int32` length and a pointer to the slots.

### Injected operators

`injectStandardOperators` injects one provisional `Num` protocol with eleven required
signatures: four binary arithmetic operations, six comparisons, and unary negation. Its
concrete `Int`, `Float`, and `Double` instances follow the same registration, signature
checking, selection, and lowering as source-declared instances.

```mml
protocol Num 'T =
  op +(a: 'T, b: 'T): 'T 60 left;
  op -(a: 'T, b: 'T): 'T 60 left;
  op *(a: 'T, b: 'T): 'T 80 left;
  op /(a: 'T, b: 'T): 'T 80 left;
  op ==(a: 'T, b: 'T): Bool 50 left;
  op !=(a: 'T, b: 'T): Bool 50 left;
  op <(a: 'T, b: 'T): Bool 50 left;
  op >(a: 'T, b: 'T): Bool 50 left;
  op <=(a: 'T, b: 'T): Bool 50 left;
  op >=(a: 'T, b: 'T): Bool 50 left;
  op -(a: 'T): 'T 95 right;
;
```

Instance bodies are native LLVM templates, except for Int division. No runtime protocol
dictionary is emitted.
The selected member ID determines an ordinary concrete callable.

| Operation | Int implementation | Float and Double template instruction |
|---|---|---|
| Binary `+`, `-`, `*` | `add`, `sub`, `mul` | `fadd`, `fsub`, `fmul` |
| `/` | runtime `__mml_int_divide` | `fdiv` |
| `==`, `!=` | `icmp eq`, `icmp ne` | `fcmp oeq`, `fcmp une` |
| `<`, `>`, `<=`, `>=` | `icmp slt`, `icmp sgt`, `icmp sle`, `icmp sge` | `fcmp olt`, `fcmp ogt`, `fcmp ole`, `fcmp oge` |
| Unary `-` | `sub %type 0, %operand` | `fsub %type 0.0, %operand` |

Every Int operation has a defined result or panics. LLVM can remove any check that depends on
an undefined value, including an array bounds check. The Int templates therefore carry no
no-wrap flags, and `/`, `%`, `<<` and `>>` call inline runtime functions that handle the
operands on which the LLVM instruction is undefined.

Integer division is signed and truncates toward zero. Float and Double share the floating-point
templates; `%type` becomes `float` or `double`. Floating-point inequality is unordered, so NaN
compares unequal; the other floating-point comparisons are ordered. Unary floating-point negation
computes `0.0 - x` instead of flipping the sign bit, so negating +0.0 or -0.0 yields +0.0.
There are no implicit numeric conversions and no injected dotted aliases.

The protocol ID is `stdlib::protocol::Num`. Each signature has a separate ID under that
protocol. Int implementations retain their stable `stdlib::bnd::<mangled operator>` IDs;
Float and Double implementations have distinct IDs under `stdlib::instance::Num::Float` and
`stdlib::instance::Num::Double`. The checker uses the shared Int-negation identity when
validating the minimum Int literal. Source lookup sees protocol signatures; lowered instance
implementation names stay private.

The compiler also injects these free operators.

- Int `%` at precedence 80, `<<` and `>>` at 55, all left-associative.
- Int unary `+` at 95, right-associative.
- Bool `and` at 40 and `or` at 30, left-associative; `not` at 95, right-associative.
- String `++` at 61, right-associative, calling `concat` through common-function injection.

### Injected functions

```scala
// I/O
fn print(s: String): Unit = @metal:ffi;
fn println(s: String): Unit = @metal:ffi;
fn mml_sys_flush(): Unit = @metal:ffi;
fn readline(): String = @metal:ffi;

// String operations
fn concat(a: String, b: String): String = @metal:ffi[mem=alloc];
fn int_to_str(n: Int): String = @metal:ffi[mem=alloc];
fn float_to_str(a: Float): String = @metal:ffi[mem=alloc];
fn str_to_int(s: String): Int = @metal:ffi;

// Random number generator
fn rng_new(seed: Int): Rng = @metal:ffi[mem=alloc];
fn rng_new_random(): Rng = @metal:ffi[mem=alloc];
fn rng_next(rng: Rng): Int = @metal:ffi;
fn rng_between(rng: Rng, min: Int, max: Int): Int = @metal:ffi;

fn int_to_int64(n: Int): Int64 = @metal:tpl["sext i32 %operand to i64"];
fn int64_to_str(n: Int64): String = @metal:ffi[mem=alloc];

// Numeric converters
fn int_to_float(n: Int): Float = @metal:tpl["sitofp i32 %operand to float"];
fn float_to_int(f: Float): Int = @metal:ffi;
fn int_to_double(i: Int): Double = @metal:tpl["sitofp i32 %operand to double"];
fn double_to_int(d: Double): Int = @metal:ffi;
fn float_to_double(f: Float): Double = @metal:tpl["fpext float %operand to double"];
fn double_to_float(d: Double): Float = @metal:tpl["fptrunc double %operand to float"];

// Buffer I/O
fn mkBufferWithFd(fd: Int): Buffer = @metal:ffi[mem=alloc];
fn flush(b: Buffer): Unit = @metal:ffi;
fn buffer_write(b: Buffer, s: String): Unit = @metal:ffi;
fn buffer_writeln(b: Buffer, s: String): Unit = @metal:ffi;
fn buffer_write_int(b: Buffer, n: Int): Unit = @metal:ffi;
fn buffer_writeln_int(b: Buffer, n: Int): Unit = @metal:ffi;
fn buffer_write_float(b: Buffer, n: Float): Unit = @metal:ffi;
fn buffer_writeln_float(b: Buffer, n: Float): Unit = @metal:ffi;
```

The compiler injects generic [array operations](../language-reference.md#array-operations)
with intrinsic bodies. The ordinary generic helper `array_new` supplies a callback
to the intrinsic `array_init`. That callback evaluates the by-name argument once
per slot.

During ID assignment, `Sequence` and `Indexed` become applications of the
corresponding array declarations. The generated references carry the bracket
expression's location for diagnostics. The written operands keep their own
locations for editor queries. The generic function `length` takes an array and
reads the slot count from its header. Field selection on structs, including
`String.length`, follows the usual field lookup rules.

Specialization retains the operation identity. `ArrayMemory` resolves element cleanup
and cloning by canonical type before emission. `ArrayEmitter` uses the target's slot
stride and alignment. The runtime checks allocation size and bounds. It also copies
command-line arguments into the same representation. The entry wrapper borrows the
array to `main` and destroys it after the call.

`ArrayBorrowAnalysis` tracks paths from binding IDs through declared fields and
index-independent element projections. A write expires earlier loans below a slot.
The analysis follows global aliases and runs after ownership inserts cleanup calls,
so a user-defined element destructor can invalidate a borrow in its caller.
A partial application binds operands and runs its operation when invoked.

A function body is evaluated with its parameters and captures as unknown inputs. The
result is a summary of what one call does:

- The returned value, the writes, the errors and the moves between owners.
- Conditions. A condition is a use that is an error for some callers only. An example is a
  borrow from one parameter that is used after a write through another parameter. The use is
  an error when both are the same array.
- Unknown calls. An unknown call runs a function that the caller supplies. It keeps its
  arguments, and its result is one more unknown of the summary.

A call replaces the inputs of the summary with its arguments and captures. It then makes the
unknown calls whose function is known. Each condition becomes an error, is dropped, or passes on
to the summary of the current function. An error that a call causes names that call. Two parts of
one value are separate storage unless native code supplies the value, so a borrow of one part and
a write to another also give a condition. A
parameter for which the module supplies no function counts as an unknown function, which can
write every slot that it receives. A body has one summary for each combination of argument
properties that change its checks, such as an owned or a borrowed struct.

Functions can call each other, so the summaries start empty and are computed again until none
changes. A new result is added to the earlier one. A call that completes unknown calls has an entry of its own in this computation,
because the supplied functions can lead back to it. These rules keep the number of values
finite:

- In a recursive call, a path that enters one field twice is cut at the argument that it
  starts with. It then covers everything below that argument.
- A result has one name for all rounds of a recursion.
- Local arrays of one binding count as one array when a condition or an unknown call mentions
  them in exactly the same places. The others have numbers that keep them apart.
- Closures that contain a closure of their own lambda share one set of captures for each lambda.

An array that a closure owns has one name in every function, made from the captured binding. A
closure in a struct or an array is found by lookup, so its creating function and its caller
could not agree on another name. Only a closure that owns its captures can be stored or
returned, so no other name of the array is in use. All closures of one lambda share the name,
and count as owners of one array.

A closure in an array slot is in use until its call returns. Replacing the slot destroys what
the closure captured, so a call that can write any slot of that array is an error. The rule
does not apply when every function that the call can run is known there and has no captures.
A function parameter counts as one that can have captures.

`ArrayBorrowAnalysis.escapes` uses the moves in the summaries to find the parameters and new
values that can outlive their function. No phase uses the answer yet.

Native calls write every slot reachable from their array arguments and invoke every
function that they receive. Those functions can receive the other arguments. A function
argument with known targets runs those targets. A function in a struct field or an array
slot is found by type, and so is a function argument that can be an unknown function. The
call then applies the writes of every function of that type that the module uses as a value,
if they reach module values, native storage or arrays that closures own. A function that
runs this way can receive a function that the module does not show, which writes every array
that it receives. The analysis computes those writes once per type. One such function can
make another native call, so the computation repeats until no type gains a write.

Results that native calls do not allocate share one native storage path and the paths of
the arguments. A result also borrows the array elements that it could be part of. A raw
pointer returned by itself has no paths or borrows. A raw pointer read from a field of a
returned struct has the borrows of that struct. Releasing a closure applies the writes
of its captures' destructors.

A call through an array element requires a known receiver and compatible targets.
Writers with the same concrete element type contribute possible targets. An unrelated
writer cannot establish the contents of a public parameter or a native result.

`float_to_int` and `double_to_int` share a runtime check in `mml_runtime.c`. A Float widens
exactly to Double, which can represent both bounds of the open interval
`-2147483649 < value < 2147483648`. Only values in that interval truncate toward zero
to a signed 32-bit Int. The comparisons reject NaN and both infinities as well. On failure
the runtime panics with the conversion name and range error before the integer cast.

`injectStringConverters` supplies `ToString` with `to_str(value: 'T): String` and
twelve concrete instances: Int, Int8, Int16, Int64, Float, Double, Bool, Char, SizeT, Unit,
String, and CString. Aliases reuse canonical instances. Each instance member names its native
converter symbol explicitly and carries `MemEffect.Alloc`; the Int, Float, and Int64 instances
call `int_to_str`, `float_to_str`, and `int64_to_str`, which are also injected as ordinary
functions. String uses its existing clone helper, and the remaining scalar converters allocate
checked copies in the runtime. Unit's source argument is evaluated but omitted from the native
call. Ordinary protocol checking supplies each concrete signature. The reference prelude mirrors
these declarations. Arrays, raw pointers, and opaque handles are excluded.

`injectStringConverters` also supplies `ToFixedString` with
`to_str_fixed(value: 'T, digits: Int): String` and Float and Double instances backed by
`float_to_str_fixed` and `double_to_str_fixed`. Like the ToString members, each names its
native symbol explicitly and carries `MemEffect.Alloc`, so the result is an owned String. The
runtime formats with `%.*f`, widening a Float to `double` first. It panics on a negative digit
count and on one whose result could reach `INT32_MAX` bytes: a String's length is an Int32, and
Darwin's `snprintf` rejects a result of exactly `INT32_MAX` bytes.

`injectStandardMath` supplies `FloatingPointMath` with `sqrt(x: 'T): 'T` and
`fabs(x: 'T): 'T`. Its Float and Double instances call the LLVM intrinsics `llvm.sqrt` and
`llvm.fabs` for `float` (`f32`) or `double` (`f64`).

---

## 10. Error handling strategy

### Error accumulation model

The compiler retains an ordered `DiagnosticStore` in `CompilerState.diagnostics`. Each record
has a compilation-local ID, the original error payload, and either `Primary` or
`Consequence(roots)` classification. Consequence roots refer directly to retained primary
records. Unknown or invalid references cannot make a diagnostic disappear.

`CompilerState.errors` projects all raw payloads and remains authoritative for error state
and codegen gating. `visibleErrors` selects diagnostics before CLI, quiet API, and LSP
conversion. Bare-error formatting APIs do not have the context needed for suppression.
Compilation continues after errors so editor queries can use partial results.

Known causes do not by themselves hide a diagnostic at a written use. Presentation coalesces
repeated consequences with the same roots, source spans, and message. For related failures at one
expression, a specific diagnostic covers a generic unresolved-result fallback; a smaller fallback
location covers an enclosing fallback. Primary diagnostics remain visible. Proven consequences
without written locations, including generated recovery wrappers, are hidden. Shared diagnostic
source extraction keeps visibility decisions and LSP ranges consistent without changing raw errors.

### Invalid nodes

The compiler wraps invalid constructs in special nodes to continue analysis:

- **`InvalidExpression`**: Unresolvable expressions (e.g., undefined references)
- **`UndefinedTypeError`**: A type reference without a matching declaration
- **`AmbiguousTypeError`**: A type reference with multiple candidates
- **`ParseTypeError`**: Malformed type syntax, distinct from an absent annotation
- **`DuplicateMember`**: Duplicate declarations (first stays valid)
- **`InvalidMember`**: Members with errors (e.g., duplicate parameters)

Partial compilation continues, LSP features work despite errors, and error messages include more context.

Failed applications, conditionals, and other result-level checks use `InvalidExpression`
with the original operands and available partial types. These types support editor queries
but do not establish an available value. `DiagnosticCauses` follows result dependencies
through resolved binding IDs, aliases, and local scopes. It retains known roots separately
from incomplete evidence; only complete evidence can justify a consequential diagnostic.
A discarded failed initializer does not taint an independent continuation. PAP elaboration continues across
independent members and through statement continuations even when the module has errors.
`ValueAvailability` propagates unavailable results through binding identities and aliases.
Type checking and availability share `TypeFailureQueries.containsInvalidType` to find explicit failed
types within composite and resolved nominal types. Cycle guards terminate recursive declarations;
absence of an explicit failed node does not itself establish usable type information.
Named type failures and cause evidence are summarized immutably against the type-declaration
index; named type availability reuses complete alias/structural checks. Member checking reuses
complete, failure-free binding summaries; failures or incomplete evidence trigger dependency
rediscovery. Availability includes only checked members,
so unchecked bodies cannot make a valid recursive signature unavailable.
Callable flow, capture contracts, and closure layouts require available prerequisites;
ownership analysis still visits the preserved operands to report independent errors. An
unavailable PAP result cannot establish capture or return ownership. A discarded result's
type mismatch does not hide a genuine use-after-move inside that expression.

### Typed errors and shared presentation

`CompilationError` is an open, data-only contract. Compiler-owned families identify failures
with enum cases and retain the source nodes, types, identities, and other facts needed to
explain them. They do not expose a `message` method. `SemanticError.TypeCheckingError` carries
`TypeError` through the semantic pipeline; the protocol and entry-point carriers follow the
same pattern. Duplicate-parameter errors retain their owning binding and duplicate parameters.

The syntax recovery nodes carry `SyntaxError`. `SyntaxError.Group` preserves an ordered list
of nested failures, including repeated reasons, their source origins, and failed text. The
presentation layer may suppress repeated sentences when describing one recovered declaration;
that does not deduplicate or replace the retained failures or their diagnostic causes.

`SemanticError.InvalidExpression` and `DanglingTerms` carry `ExpressionError`, whose families
cover expression requirements, ownership, and destruction. Closure layout errors retain a
`ClosureEnvironmentReason` and the affected lambda through semantic and code-generation
boundaries. `CodeGenError` carries a `CodeGenReason` and optional source node; grouped field
failures retain their original `CodeGenError` values rather than joined messages.

Toolchain failures distinguish confirmed missing executables, process-start failures, and
unsuccessful exits. They retain argument boundaries, the operation, exit status, and external
stderr. File, resource, target, and triple failures carry specific reasons and relevant paths.
Only a confirmed missing tool invalidates the tool-verification marker. External exception
text, process output, and parser-library traces remain opaque data.

`diagnosticMessage` in `util/error/print/DiagnosticMessage.scala` dispatches to family-specific
presentation functions. Those functions use ordinary Scala string interpolation with typed
fields; there is no template registry. CLI printers add locations, snippets, and colors. LSP
conversion adds ranges and category labels. Quiet API output uses the same message functions.
Warning and AST/debug presentation use the same separation between data and wording.
Unknown extension errors remain representable and have no LSP conversion contract.

Source selection and diagnostic visibility are independent of rendering. For example,
`SemanticError.InvalidEntryPoint` retains either the checked binding for a non-public `main`
or invalid return type, or the module source for a missing valid entry point. Both CLI printers,
LSP, and plain API output share `entryPointMessage`; no consumer infers the reason from its text.
Semantic tests assert typed reasons, payloads, and identities. Rendering tests assert wording,
source ranges, and output layout separately.

## 11. Code generation: native templates

When the compiler encounters a call to a function or operator with `@metal:tpl["..."]`, it emits
the template inline rather than generating a function call.

### Expression control flow

Expression emission returns its last introduced block in `CompileResult.exitBlock`. `None`
means evaluation remains in its incoming block. Sequential evaluation retains the latest
nonempty exit, including Unit arguments without LLVM operands. Calls preserve argument and
evaluated-callee exits in evaluation order; operators preserve operand exits. Enclosing
conditionals and loop back edges use these results as PHI predecessors. Deferred function
bodies keep their block labels separate from the enclosing expression.

Module values follow the same linkage rules as functions. The emitter gives public
definitions external linkage and protected and private definitions `internal` linkage.
Direct Int, Bool and String literals define LLVM constants. Initializer functions write
all other stored values, including Float and Double literals, to writable `global`
storage. Unit literals need no storage.

String literals in expressions construct their `{ length, data }` value with SSA
`insertvalue` instructions, pointing at global constant bytes. Registration encodes each
distinct literal as UTF-8. The constant array, LLVM escapes, and String length all use
those bytes. Global bindings and
expression literals share the registered constant. Literal evaluation requires no temporary stack
allocation, including inside unoptimized loops. The String layout and native ABI are unchanged. Alias
metadata describes actual memory operations, such as capture stores and loads, rather than
literal aggregate construction.

`OwnershipResults` emits the scoped `YieldOwnership`/`BindOwnership` protocol within the same
function. An ownership conditional joins its ordinary value and Boolean witness with separate
SSA PHIs, both using the actual branch exit blocks. `BindOwnership` adds the two resolved
bindings to one continuation scope. Cleanup can preserve both operands while evaluating frees.
Both results stay within the function, without a runtime pair or additional closure fields.
Ordinary expression emission rejects a bare `YieldOwnership` outside this protocol.

Conditional capture promotion can introduce blocks at a closure's creation site. Emission
propagates the promotion's exit block to enclosing calls and conditionals; deferred closure
bodies receive only the already-owning payload. Callable analysis, traversal, and indexing visit
ownership initializers and continuations, keeping local callable facts and binding IDs visible.

### Native library inputs

`CodegenStage` supplies `CompilerState.linkEntries` to one `LlvmToolchain.compile` entry point.
It returns the compilation result and pipeline timings; `config.showTimings` controls timing
collection, with an empty vector when disabled. Executable linking appends ordered, repeated
`-l<name>` arguments after the program input. Runtime compilation, probing, optimization,
assembly, and object emission receive no directive-derived library arguments.

Library-mode validation adds one `DiscardedLinkDirective` warning per entry. The CLI prints
`linking directives are discarded in library mode` at each entry's source location; quiet
compilation APIs retain warnings in compiler state. Library output keeps its separate module
and runtime objects, leaving dependencies to the consumer's final link. AST and IR modes
retain the directive without library lookup; IR carries it in a comment.

Runtime object and bitcode cache keys include the embedded runtime source contents as well
as target and compiler flags. A cache miss refreshes the extracted C source before compiling.
Changes to runtime layouts require rebuilding generated program objects and libraries.

### LLVM optimization

For executables, `opt` internalizes the linked program and runtime before running the
default pipeline at the selected optimization level. Only `main` is on the public API
list. This lets LLVM propagate values of globals that it can prove have no other writers.
Dead-global elimination follows optimization. Libraries use the default pipeline alone
so their exported definitions remain available to callers.

### AddressSanitizer instrumentation

With `-s`, the emitter adds `sanitize_address` to both shared function attribute groups.
This includes ordinary functions, closure and PAP entries, destructors, native adapters,
global initializers, and the executable entry point. The attribute enables instrumentation;
the LLVM ASan pass inserts the memory-access checks.

Sanitized executable builds defer LLVM passes while compiling runtime bitcode with Clang's
`-Xclang -disable-llvm-passes`. The linked module therefore contains sanitizer-eligible
functions without the `nosanitize_address` flag that marks completed instrumentation.
`opt` runs `asan` once on the combined module after dead-global elimination,
with `--asan-use-after-scope`, retaining Clang's
stack-scope checks. The command-line option supports both LLVM 20 and LLVM 23.
Instrumenting after internalization preserves the linkage required
by ASan's generated globals. Runtime bitcode cache identity includes the deferred-pass flags.

Sanitized library builds run ASan after optimizing the generated module, without executable
internalization. Their separate runtime object is instrumented by Clang. Consumers must
link both objects with `-fsanitize=address` to supply the sanitizer runtime. Ordinary builds
omit the function attribute, deferred-pass flags, and ASan pass.

`AsanInstrumentationTests` verifies emitted attributes and executes valid and deliberately
faulty generated closure destructors through executable and library compilation at O0/O3.
Negative controls require the ASan use-after-free diagnostic, not just a nonzero exit.
Leak detection observes allocation reachability; generated-code access checks establish
separate coverage for invalid reads and writes.

### Native aggregate ABI

`TargetLayout` uses Clang's LLVM data layout to calculate recursive field offsets, padding,
size, and alignment. Native argument packing, closure allocation, closure parameter metadata,
and TBAA field offsets share this calculation.

`NativeAbiPlan` classifies a complete native signature before emitting its declaration or
call. The supported targets are x86-64 System V on Linux/macOS and AArch64 on Linux/macOS;
other target ABIs produce a diagnostic. x86-64 classification merges integer and SSE fields
into eightbytes, accounts for the return-buffer register, and spills an entire aggregate when
either register bank is exhausted. AArch64 classification recognizes nested homogeneous
floating aggregates and passes other small aggregates in general registers. LLVM lowers
the resulting aggregate operands according to the target's register and stack rules. Apple
AArch64 also requires narrow scalar extension attributes.

The immutable plan contains direct, coerced, and indirect arguments and returns, with their
attributes and alignment. Declarations, native calls, function-value adapters, destructors,
and generated runtime calls use the same planner. Packing temporaries include space for
rounded register loads and initialize storage; unpacking reconstructs the source aggregate.
Calls needing scratch storage share a generated adapter for each native symbol and signature.
The adapter owns packing and return temporaries until it returns, bounding their lifetime
across loops and recursion. Its `inlinehint` attribute lets LLVM remove the boundary during
optimization. Ordinary MML calls use the MML function ABI.

The deterministic C fixtures in `AggregateAbiTests` exercise mixed, nested, padded, small,
large, and empty aggregates, argument-register exhaustion, and return values. Separate tests
cross-compile against Clang for all four targets and execute on the host with sanitizers.
The MML integration fixture runs frontend and codegen APIs, links their emitted module and
runtime objects with a C driver, and checks native calls, function values, and destruction.

### Callable values

Value lowering distinguishes emitted callable symbols from globals that store function values
using resolved binding identity. A callable symbol produces `{ entry pointer, null environment }`;
reading stored function values uses the ordinary load path. Global initializers store the
result operand directly, including literal closure pairs.

`ClosureEntries` emits an adapter with the ordinary MML arguments and a trailing environment
pointer. The adapter ignores its environment and forwards to the target using shared call
lowering. Native argument packing, structure returns, symbol overrides, and inline templates
follow the same rules as ordinary calls. Unit parameters have no LLVM operand; Unit-returning
entries emit `ret void`. Consuming pointer parameters retain their `noalias` attributes.

Adapters are generated on demand and reused by resolved binding ID in `CodeGenState`.
Their definitions and registry survive deferred-body compilation. Non-capturing tail-recursive
local functions share the closure-entry emitter. Constructing a callable value neither invokes
its target nor allocates an environment. Explicit direct calls retain the target's plain entry.

### Parameter lowering

`ParameterLowering` retains each source parameter and index, its LLVM type, and an ordered
runtime projection. Function definition headers, ordinary bodies, closure entries, direct local bodies,
and loopified bodies use this projection. Nullary callable types accept a Unit expression
without declaring a lexical parameter. Other parameter/type count mismatches are codegen errors.

Body scopes retain Unit parameters as literal Unit bindings without registers or PHIs. Runtime
parameters use the emitter's argument or PHI registers. Local values, callable targets and
captures are keyed by resolved ID. Computed parameter types take precedence over source
annotations. Missing types produce diagnostics. Each emitter adds its own captures, recursive
self bindings and environment parameters. Forwarding adapters use only the runtime projection.

A failed local lookup can load global storage only when the reference resolves to a module
binding. One module constructor runs the initializers in source order, because LLVM can
reorder separate constructors that share a priority. Unit globals have no storage. Their
initializers run for effects and reads produce Unit without a load. Missing local bindings and
unresolved references produce codegen errors. Argument evaluation remains separate from parameter
projection: all argument expressions execute before Unit operands are omitted.

Closure environment layouts likewise omit Unit fields while capture scopes retain literal Unit
bindings by resolved ID. Each evaluated operand stays paired with its capture in layout order.
Distinct slots have distinct field IDs even when the captured names coincide. Allocation,
capture access and destruction share the same physical layout. Unit-only environments retain
only the headers required by their ownership mode.

### Direct local-entry optimization

Binding emission must choose an entry before it reaches the binding's uses. `LocalCallableAnalysis`
therefore analyzes the final typed module once, before LLVM emission. It records uses of
non-capturing local lambda bindings and maps simple aliases to their original binding IDs,
counting fully applied direct calls separately from value uses. Parenthesized references preserve
alias identity.
Passing, returning, storing, or capturing a callable requires a value. A separately emitted
lambda body sees its runtime captures and its recursive self target; outer callable knowledge
does not cross that boundary. Conditional and field-selected callees retain value lowering.

A candidate with a direct call gets a plain entry in `LocalCallableEmitter`. Local scope entries
distinguish runtime operands from callable targets carrying canonical identity, typed signature,
and entry symbol. Binding emission returns state, scope entry, and exit block without allocating
a register for a callable. Aliases retain the target, and callable lookup checks resolved identity.

The entry is registered before body emission to support recursion. Ordinary bodies accept only
user arguments; tail-recursive bodies reuse plain-entry loopification. Arguments execute once
in source order, including Unit expressions whose results need no LLVM operand. Value uses
materialize a null-environment closure through `ClosureEntries`, sharing one adapter per
canonical binding. Adapters are created when emitting value uses, rather than preallocated from
the analysis counts. Their registry survives deferred-body emission so a later use can reuse an
adapter first requested inside another body. Captures store that closure value: the receiving
body has environment loads, not access to the enclosing function's scope or SSA registers, and
calls the stored value through the ordinary closure ABI. Direct calls and adapters share
a body; value-only local lambdas use closure-value emission.

The optimization preserves source-language semantics and ownership rules. Proven PAP captures also
qualify their non-capturing targets for plain entries. General capture elimination is not yet
implemented. Ownership analysis handles tail recursion across eligible owned-closure cleanup
before local-entry selection.
`LocalCallableCodegenTests` checks entry signatures, aliasing and shadowing, recursion, value
adapters and captures, effect order, and consuming parameters with LLVM assembly and native execution.

### Known targets through partial application

`CallableTargetAnalysis` follows immutable binding IDs, aliases, parentheses, captures, application
results, constructor fields, and conditional results. Its complete value-flow result includes
unknown sources: a known branch merged with an unknown branch stays unknown. Different closures
may share one entry while carrying different environments. Function parameters receive evidence
only from the application whose result is being analyzed; collecting observed callers does not
specialize an emitted function body. Recursive or unresolved result flow falls back to unknown.

Entry symbols are registered before body emission. `KnownCallableEntry` distinguishes plain
entries, closure entries with a trailing environment operand, and top-level call lowering.
Known calls name that entry directly; unknown calls retain the closure-pair indirect path. Source
conditions, qualified callees, supplied arguments, and Unit effects keep their evaluation behavior.
Ordinary value consumers receive the closure pair, using an adapter for a plain entry.

`ClosureEnvironmentLayout` describes physical PAP payloads independently of semantic captures.
A known non-capturing callable needs no payload field; a known capturing callable stores only
its environment pointer. Other captures retain their ordinary representation. Allocation size,
field stores and loads, environment parameter attributes, destruction, and alias metadata use
the same projected layout. Captured environment pointers enter the residual body's scope together
with the known entry identity. Removing a field that has payload cleanup is rejected.

For an environment-only callable field, destruction invokes the same cleanup target on the loaded
pointer without extracting it from a closure pair. Transfer-bearing entries disarm their environments.
The public function-value ABI is `{ entry pointer, environment pointer }`. Captured environments
are stored as pointers; flattening their fields into the enclosing environment is not yet implemented.

### Template extraction

Code generation resolves the callee ID to a binding before extracting its native template.
For operators, `getNativeOpTemplate` checks the binding's arity. Function calls use
`extractTemplate(binding)` directly. Both paths read `NativeImpl.nativeTpl`.

### Template substitution

Templates use placeholders that are substituted at compile time:

| Placeholder | Description | Example |
|-------------|-------------|---------|
| `%type` | LLVM type of first argument | `i64`, `float` |
| `%operand` | Single argument value (unary ops/functions) | `%0` |
| `%operand1`, `%operand2`, ... | Multiple arguments (1-indexed) | `%0`, `%1` |

### Emission process

1. Compile arguments to get LLVM operand values
2. Substitute placeholders in template with actual values
3. Prepend `%result =` to the instruction
4. Emit the instruction inline

**Example**: For `fn ctpop(x: Int): Int = @metal:tpl["call i32 @llvm.ctpop.i32(i32 %operand)"]`
called as `ctpop 255`:

```llvm
%1 = call i32 @llvm.ctpop.i32(i32 255)
```

### Use cases

- **LLVM intrinsics**: `llvm.ctpop`, `llvm.sqrt`, `llvm.smax`, etc.
- **Primitive operators**: `add`, `sub`, `mul`, `icmp`, etc.
- **Bitwise operations**: Custom bit manipulation via LLVM instructions

---

## 12. Code generation: struct constructors

When `FunctionEmitter` encounters a `Lambda` whose body is a single `DataConstructor` term,
it dispatches to `compileStructConstructor` instead of the regular expression compiler.

### Emission steps

1. **Allocate**: `alloca %struct.T` on the stack.
2. **Store fields**: For each struct field, compute a `getelementptr` to the field offset and
   `store` the corresponding parameter value. TBAA struct-field tags are attached to each store.
3. **Load and return**: `load %struct.T` from the stack allocation and `ret`.

The constructor trusts that its parameters are already owned (heap-typed params are marked
consuming by `MemoryFunctionGenerator`), so no cloning happens inside the constructor body.

### Example

Given `struct Point { x: Int, y: Int }`, the generated LLVM IR is:

```llvm
define %struct.Point @Point(i32 %0, i32 %1) #0 {
entry:
  %2 = alloca %struct.Point
  %3 = getelementptr %struct.Point, ptr %2, i32 0, i32 0
  store i32 %0, ptr %3          ; x
  %4 = getelementptr %struct.Point, ptr %2, i32 0, i32 1
  store i32 %1, ptr %4          ; y
  %5 = load %struct.Point, ptr %2
  ret %struct.Point %5
}
```

Struct values are semantically value types. They live on the stack and are returned by value.
LLVM's optimizer typically promotes the `alloca`/`load` pair to registers (SROA pass).

---

## Appendix A: source tree overview

### Compilation flow

```mermaid
flowchart TD
    Source[Source Code] --> Parse[Parser]
    Parse --> PEC[ParsingErrorChecker]
    PEC --> Inject[Stdlib Injection]
    Inject --> DNC[DuplicateNameChecker]
    DNC --> IDA[IdAssigner]
    IDA --> TR[TypeResolver]
    TR --> CG[ConstructorGenerator]
    CG --> AD[Array destructors]
    AD --> MFG[MemoryFunctionGenerator]
    MFG --> CR[Struct Clone registration]
    CR --> PC[ProtocolChecker]
    PC --> AC[Array Clone registration]
    AC --> RR[RefResolver]
    RR --> CB[Struct Clone bodies]
    CB --> OG[OperatorCoherence]
    OG --> ER[ExpressionRewriter]
    ER --> S[Simplifier]
    S --> CA[CaptureAnalyzer]
    CA --> TC[TypeChecker]
    TC --> FM[FnMonomorphizer]
    FM --> ACC[Concrete array Clone registration]
    ACC --> CHECKED[Save checked module]
    CHECKED --> BN[ByNameElaborator]
    BN --> CAC[Concrete capture analysis]
    CAC --> CAH[Concrete array destructors]
    CAH --> PAP[PartialApplicationElaborator]
    PAP --> CMG[ClosureMemoryFnGenerator]
    CMG --> SD[Struct Destructor Bodies]
    SD --> AE[Resolve array element helpers]
    AE --> OA[OwnershipAnalyzer]
    OA --> DB[Closure Destructor Bodies]
    DB --> TRD[TailRecursionDetector]
    TRD --> DV[DestructionValidator]
    DV --> VAL[Pre-Codegen Validation]
    VAL --> RT[Resolve Triple]
    RT --> LI[Llvm Info]
    LI --> TA[Resolve cached Clang target attributes]
    TA --> EM[Emit LLVM IR]
    EM --> WI[Write LLVM IR]
    WI --> TOOL[LlvmToolchain Compile]
    TOOL --> Binary[Native Binary / Output]
```

### Module organization

**CLI** (`modules/mmlc/`)
- `Main.scala` - Entry point, CLI handling
- `CommandLineConfig.scala` - Command-line argument definitions

**Compiler Library** (`modules/mmlc-lib/`)

- **ast/**: `AstNode.scala` (AST definitions)
- **parser/**: `Parser.scala`, `MmlWhitespace.scala`
- **compiler/**: `IngestStage.scala`, `SemanticStage.scala`, `CodegenStage.scala`, `Compilation.scala`, `FileOperations.scala`
- **semantic/**: Phase implementations (`ParsingErrorChecker`, `DuplicateNameChecker`, `IdAssigner`, `TypeResolver`, `ConstructorGenerator`, `ProtocolChecker`, `RefResolver`, `OperatorCoherence`, `ExpressionRewriter`, `Simplifier`, `TypeChecker`, `MemoryFunctionGenerator`, `ResolvablesIndexer`, `TailRecursionDetector`, `OwnershipAnalyzer`)
- **semantic/stdlib/**: [Standard library injection](#9-standard-library-injection)
- **ast/queries/**: Shared facts over AST nodes and indexes, independent of semantic phases and
  registry state. `DeclarationQueries` supplies callable metadata, source names, and recorded
  instance implementation IDs; `IntrinsicBody` recognizes function bodies that consist of one
  intrinsic; `ConcreteTypeKey` identifies a concrete type and its aliases; `ValueScope` constructs lexical value levels; `OperatorQueries`
  supplies operator candidates and grouping outcomes. `TypeQueries` supplies canonical types,
  nominal declarations, and display names; `NativeTypeQueries` supplies native representation
  and pointer facts; `TypeFailureQueries` finds explicit type failures; `TypeMemoryQueries`
  supplies destruction requirements, aggregate type properties, and destructor names.
  `MemoryFunctions` and `DestructionTargets` select memory-operation targets; `ApplicationQueries`
  supplies application structure and callee signatures; `SourceQueries` supplies source-span facts.
- **codegen/**: `LlvmIrEmitter.scala`, `LlvmToolchain.scala`, `emitter/*`
- **api/**: `ParserApi.scala`, `SemanticApi.scala`, `FrontEndApi.scala`, `CompilerApi.scala`, `CodeGenApi.scala`, `NativeEmitterApi.scala`
- **lsp/**: LSP server, diagnostics, document manager
- **dev/**: Dev loop utilities
- **errors/**: Phase error types
- **util/**: Pretty-printing, error formatting, pipeline helpers

## Summary

The MML compiler flows through staged pipelines:

1. **IngestStage**: Parse source, collect parser counters, lift parse errors.
2. **SemanticStage** runs the following phases in order.
   Stdlib injection -> DuplicateNameChecker -> IdAssigner -> TypeResolver ->
   ConstructorGenerator -> array destructors -> MemoryFunctionGenerator ->
   struct Clone registration -> ProtocolChecker -> array Clone registration ->
   RefResolver -> struct Clone bodies -> OperatorCoherence -> ExpressionRewriter ->
   Simplifier -> CaptureAnalyzer -> TypeChecker -> FnMonomorphizer ->
   concrete array Clone registration -> save checked module -> ByNameElaborator ->
   concrete CaptureAnalyzer -> concrete array destructors ->
   PartialApplicationElaborator -> ClosureMemoryFnGenerator -> StructDestructorBodyGenerator ->
   array element helpers -> OwnershipAnalyzer -> ClosureDestructorBodyGenerator ->
   TailRecursionDetector -> DestructionValidator.
3. **CodegenStage**: Pre-codegen validation -> resolve target triple -> gather LLVM tool info -> resolve cached Clang CPU/features -> emit LLVM IR -> write IR -> native compilation.

Each phase takes a `CompilerState` and returns an updated one. Timings are recorded via `CompilerState.timePhase`/`timePhaseIO`. Errors accumulate without halting compilation, so partial results remain available for the LSP.

---

## Reference

- **Recovery and diagnostic causes**: See [Keeping useful compiler results after an error](../articles/2026-10/2026-10-25-error-recovery-and-diagnostic-causes.md)
  for the problem, implementation strategy, detailed mechanisms, and performance evidence.
- **Codebase structure**: See [Source tree overview](#appendix-a-source-tree-overview).
- **Operator handling**: See [DuplicateNameChecker](#semantic-phase-1-duplicatenamechecker)
  for arity-based name checks and [ExpressionRewriter](#semantic-phase-9-expressionrewriter)
  for precedence and application rewriting.
- **Code generation**: See [Native templates](#11-code-generation-native-templates) and
  [Struct constructors](#12-code-generation-struct-constructors).
