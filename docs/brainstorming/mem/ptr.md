# Ownership of `Ptr 'T`

**Draft for discussion.** All proposed behavior, examples and syntax in this
[pointer ownership](../../../context/tasks/pointer-ownership.md) draft are
provisional. Sections describing current behavior provide context.

`Ptr` is an intrinsic type constructor. Pointers follow MML's ordinary ownership
rules. The next design question is **what does holding a pointer let you do?**

## A pointer as a capability

**Working idea.** A pointer can give its holder permission to perform operations
on a resource. Consider a memory-mapped device register. A driver might lend
permission to read the register, keep permission to write it, then transfer
control to another driver. The address stays the same. The former owner loses
the right to use it. Neither driver allocated the register or should free it.

Keep [three questions][contracts] separate.

- **Type.** What does `'T` say about the value at the address?
- **Ownership.** Who holds the authority to act on the resource? Who borrowed
  that authority, from whom, and for how long?
- **Operations.** Which actions does the resource permit, and which of those
  may the owner lend to someone else?

The table sketches possible rules. In particular, permission to write through
a borrow is open. An owner can only lend permissions it has.

| Operation | Borrower | Owner |
|---|---|---|
| Read | If the borrow permits reading a live value | If the resource permits reading a live value |
| Write | Depends on the mutation rules for the borrow | Depends on the resource's mutability |
| Lend access | Within the original permissions and lifetime | Within the resource's permissions and lifetime |
| Transfer ownership | No | Yes, subject to outstanding borrows |
| Drop the resource | No | Yes, according to its drop contract |
| Return or capture | Only if the borrow stays valid for every use | By moving ownership, subject to any lifetime bounds |

The [`Unique` proposal][decisions] already allows a no-op drop. For a device
register or static storage, dropping the capability could end permission to
use it without touching the underlying storage. A foreign handle might require
a call to close it. An allocation might require a call to free it. In all three
cases the compiler must still check moves and borrows.

**Where to resume.** Could a driver lend read access while retaining write
access? What prevents a borrower from writing, even after the address passes
through `RawPtr`? Decide which guarantees belong to `Ptr 'T`, which belong to
the operations a resource exposes, and how the first owner obtains that authority.

## Start with an array

The compiler accepts both of these [native array examples][failures] today.

```mml
let a = ar_float_new 10;
let b = FloatArray a.length a.data;
```

Both arrays release the same buffer. The constructor needs ownership of the
buffer, but reading `a.data` only lends it to the caller.

```mml
fn dangling(): FloatPtr =
  let a = ar_float_new 10;
  a.data
;
```

The function releases `a` before returning its data pointer. Naming the pointer
with `let p = a.data` and returning `p` has the same problem.

Under this design, both programs fail ownership checking. A local use of
`a.data` remains legal while `a` keeps the buffer alive. [Field visibility][access]
determines who can read the field. Even code with full access must obey these rules.

## Type and representation

Like [`Array`][array-type], `Ptr` takes exactly one MML type argument. `Ptr Float`,
`Ptr String` and `Ptr (Ptr Int)` are complete types. Bare `Ptr` is incomplete.

The argument is invariant. Resolve aliases before comparing types, so `Ptr Int`
and `Ptr Int32` agree. `Ptr Float` and `Ptr Int32` remain distinct even though both
pointees occupy four bytes. Code generation derives the native representation from
the resolved type. The pointer itself occupies one native pointer.

This follows the same approach as intrinsic arrays and can be specified
independently of general-purpose generic structs.

## Ordinary ownership rules

The [memory model][states] already distinguishes a value's type from the
ownership state of a binding. Both signatures below use the same pointer type.

```mml
fn inspect(p: Ptr Float): Unit
fn consume(~p: Ptr Float): Unit
```

- A successful allocation with an owning result gives the caller one owner.
  A function can also return ownership by moving a pointer it received through
  a consuming parameter. That transfer requires no new allocation.
- `inspect` borrows its argument for the call. The caller keeps ownership.
  `consume` takes ownership. The caller cannot use the moved value again.
- Binding an owned pointer to a new name moves it. Binding a borrowed pointer
  to a new name preserves the borrow and its dependency on the original owner.
- The final owner discharges the [`Unique.drop` obligation][unique] exactly once.
  A borrower never drops the pointer. There is no general `Clone` for `Ptr 'T`.
  A derived struct clone cannot duplicate ownership by copying an address.

### Following a borrow

Suppose `a` owns a native float array and `p` is bound to `a.data`. In these
examples `take_array` consumes its array argument. Each row starts from the same
initial state.

| Use | Expected result |
|---|---|
| `inspect p` followed by `take_array a` | Accept. The call finishes before the move. |
| `take_array a` followed by `inspect p` | Reject. The borrow depended on the former owner. |
| `consume p` | Reject. Only the array owns the buffer. |
| `FloatArray a.length p` | Reject. The data parameter consumes its argument. |
| Bind `FloatArray` to a name, then call it with the same arguments | Reject. The constructor keeps its consuming parameter. |
| Return a closure that captures `p` while `a` dies locally | Reject. Capturing the borrow preserves its lifetime bound. |

If a branch selects between `a.data` and `b.data`, each path must keep the
selected owner valid through the last use. A borrow passed as an earlier
argument must also survive evaluation of later arguments and the call itself.
A diagnostic should identify the borrow, the owner and the invalidating use.

An owning constructor must receive ownership even if the language later adds
[borrowing struct construction][structs]. A borrowing record would inherit its
fields' lifetime bounds. Moving that record cannot turn a borrow into an owner.

## When the resource is an allocation

**Open.** Consider a buffer with room for ten strings. Three slots hold owned
strings and seven are uninitialized. Releasing just the buffer leaks the three
strings. Dropping all ten reads uninitialized storage. The type `Ptr String`
and the address alone cannot tell the destructor which slots to visit.

Two possible cleanup contracts for heap storage are worth comparing.

| Contract | What drop does | What the design must guarantee |
|---|---|---|
| Own the allocation | Release the storage through the matching deallocator. | Whoever initializes values in the storage must track and destroy them before release. |
| Own one initialized value and its allocation | Drop the value, then release the storage. | Construction must establish one live value. Arrays and partially initialized storage need a separate representation or owner. |

The first fits the existing array layout. The second makes a standalone owned
`Ptr String` sufficient to destroy one string. Neither lets an ordinary pointer
infer the number of live elements.

Under the first option, an array could own the allocation through its pointer
field and take responsibility for its elements. It would drop each live element,
then drop the field once. The [native runtime][runtime] already performs both
steps in `__free_StringArray`. Adding a second field release would free the
buffer twice. A custom destructor must account for every owned field exactly once.

Consider a helper that allocates the ten slots and initializes the first three.
Can it transfer the entire responsibility to its caller by returning only
`Ptr String`? If the caller needs the initialized count, the helper must pass
that information along or finish construction and return an array.

### Access and mutation

The [intrinsic array design][arrays] keeps the pointer private, uses the same
count for allocation and length, and initializes every slot before exposing
the array. Even a valid transfer of storage cannot justify an arbitrary length.

A borrow of the buffer and a borrow of a string in the buffer have different
lifetimes. Replacing the string can invalidate the second while the allocation
stays live. Moving or releasing the array affects both. Any pointer operation
that writes a slot must participate in the [mutation checks][mutation], including
writes through a helper or foreign call.

Still to decide are which operations can allocate, initialize, read, replace or
move out a value, what permits mutation through a borrow, and how to handle
null, empty allocations and interior pointers. An interior address alone
cannot authorize release of the allocation.

## Safer interop with `@metal`

The goal is to check foreign calls with the same ownership rules as MML calls.
The compiler cannot inspect a foreign implementation. The binding author
describes its behavior once through `@metal`. The ownership analyzer uses
those facts at every call site and follows the resulting moves and borrows
through ordinary MML code. The checks depend on the binding accurately
describing what the foreign code does.

### What may the callee do?

These hypothetical C functions all accept a `void *`. Each needs a different
contract from its caller.

| Declaration | Example contract |
|---|---|
| `void inspect(void *p);` | Read during the call. |
| `void update(void *p);` | Write during the call. Check which borrows the write invalidates. |
| `void register_buffer(void *p);` | Keep access after the call until the caller unregisters the buffer. |
| `void release(void *p);` | Consume ownership and release the resource. |

Mutation, retention and consumption are independent. For example, a library
could retain read access while the caller remains responsible for cleanup.
The caller must keep the buffer valid until registration ends. How MML
expresses and checks that interval is open. A call-scoped borrow alone
cannot justify registering the buffer.

### What does the caller receive?

Today [`@metal:ffi`][effects] accepts `mem=alloc` for a fresh owned result and
`mem=static` for static or existing storage. Neither names the argument that
keeps a borrowed result alive. [`@metal:repr`][repr] describes native types
and can associate a heap type with a deallocator through `free=`.

**Draft syntax.** These hypothetical bindings reuse the existing `mem`
attributes and explore two new attributes, `borrow` and `ownership`.

```mml
fn allocate(n: Int): Ptr Int =
  @metal:ffi[mem=alloc];;

fn buffer_data(b: Buffer): Ptr Int =
  @metal:ffi[borrow=b];;

fn version(): Ptr Char =
  @metal:ffi[mem=static];;

fn acquire(): Handle =
  @metal:ffi[ownership=owned];;
```

- `allocate` gives the caller a fresh allocation and responsibility for it.
- `buffer_data` lends access to storage held by `b`. Returning that pointer
  from a function that drops its local buffer would fail the same check as
  returning `a.data`. The binding must also describe operations that invalidate
  the pointer while `b` is still alive, such as resizing the buffer.
- `version` promises that the returned character data has static lifetime.
  The caller cannot free it. Should `mem=static` require this stronger promise?
- `acquire` could transfer a handle from a pool. The caller owns the handle
  and might have to return it to the pool on drop. Acquisition says nothing
  about whether the library allocated anything during the call.

The proposed division of responsibility keeps `~` for consuming parameters
and `Unique.drop` for the resource's cleanup contract. `@metal:ffi` supplies
facts about foreign behavior that the compiler cannot infer. Whether general
[result contracts][results] and mutation effects can express these facts
without pointer-specific syntax remains open.

### What survives conversion to `RawPtr`?

Keep `RawPtr` distinct from `Ptr 'T` and retain nominal resource types such as
`CString`, `Buffer` and `Rng`. Erasing the pointee type must preserve lifetime
and access restrictions and account for any outstanding cleanup obligation.

**Open.** Can a source-level `RawPtr` carry ownership even when there is
nothing to free?

- Allow owned and borrowed raw pointers. An owned raw pointer must keep its
  release contract through moves and type erasure. Determine how the compiler
  selects the right destructor when two foreign allocators return the same type.
- Allow only borrowed or static raw addresses in ordinary MML. Keep ownership
  in a typed pointer or nominal handle. An API that transfers ownership as
  `void *` would need a binding that describes the owning resource.

In either design, passing `a.data` as a raw address to a call that only reads it
is a borrow. The callee cannot free it or keep it beyond the agreed lifetime.
Converting the address back to a typed pointer cannot grant ownership.

Today [`mml_free_raw`][raw-free] accepts an untracked, non-consuming `RawPtr`.
The compiler also uses `RawPtr` for both [closure environments and destructor
addresses][closures]. An environment can require release. Its destructor address
is executable code. A blanket rule to free every raw pointer would be wrong.

## Native type migration

The [injected types][types] are the starting point. These are candidate mappings.

| Current type | Current use and cleanup | Proposed treatment |
|---|---|---|
| `CharPtr` | `String` releases owned byte storage. Literals have static storage. | Consider `Ptr Char` or `Ptr Int8` after deciding the byte contract. |
| `Int32Ptr`, `FloatPtr`, `DoublePtr` | The corresponding native array releases its buffer. | `Ptr Int32`, `Ptr Float`, `Ptr Double` |
| `StringPtr` | `StringArray` drops strings and releases the buffer. | `Ptr String` depends on the storage contract above. |
| `Int64Ptr` | No owning array in the injected definitions. | Check each binding for ownership before adopting `Ptr Int64`. |
| `CString` | `to_cstr` allocates a NUL-terminated copy. `free_cstr` calls C `free`. | Preserve its termination and release contract. |
| `Buffer`, `Rng` | Each has a runtime destructor. `Buffer` also owns internal storage. | Keep nominal handles and their destructors. |
| `RawPtr` | Opaque native address with no automatic cleanup. | Resolve the source and compiler uses separately. |

## Compiler impact

The [ownership analyzer][analyzer] already follows borrowed field dependencies.
It uses destruction requirements to decide which field types participate.
The [native constructor rewrite][constructors] similarly uses heap status to
mark consuming parameters. The element-specific pointers lack that status.
This explains why the two array examples bypass the expected checks.

The device example tests the same assumption from another direction. If a
pointer can transfer authority with a no-op drop, the compiler must track
ownership even when it emits no cleanup instructions.

The first design test is to trace `FloatArray.data` through a projection, an
alias and a consuming constructor, including a constructor passed as a value.
Then check a successful ownership transfer and verify exactly one release on
each path. Repeat with `StringArray` to exercise element cleanup.

The larger migration also needs resolved [native pointee types][parity],
[struct clone derivation][clone] that respects pointer ownership, and a review
of [LLVM parameter attributes][lowering]. The emitter currently gives consuming
pointer parameters `noalias`. The [ownership rules][decisions] allow temporary
aliases. Any stronger guarantee needs its own justification.

[contracts]: types-modes-effects-discussion.md#questions-to-keep-separate
[failures]: ../../../context/tasks/double-and-n-body.md#native-array-ownership
[access]: ../../../context/tasks/field-access-qualifiers.md
[array-type]: ../language/intrinsic-arrays.md#one-type-constructor
[states]: ../../memory-model.md#ownership-states
[unique]: mem-evolution.md#owned-pointers
[structs]: ../language/struct-capture-ownership.md
[runtime]: ../../../modules/mmlc-lib/src/main/resources/mml_runtime.c
[arrays]: ../language/intrinsic-arrays.md#native-array-failures-to-avoid
[mutation]: ../language/intrinsic-arrays.md#mutation-effects-and-borrows
[effects]: ../../language-reference.md#memory-effects-on-native-functions
[repr]: ../../language-reference.md#custom-deallocation-functions
[results]: types-modes-effects-discussion.md#state-the-return-contract-before-removing-inference
[raw-free]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/CommonFunctions.scala
[closures]: ../../design/compiler-design.md#semantic-phase-14-closurememoryfngenerator
[types]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/stdlib/Types.scala
[analyzer]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/OwnershipAnalyzer.scala
[constructors]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/MemoryFunctionGenerator.scala
[parity]: ../../../context/tasks/prelude-source-representation-parity.md
[clone]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/semantic/StructCloneGenerator.scala
[lowering]: ../../../modules/mmlc-lib/src/main/scala/mml/mmlclib/codegen/emitter/ParameterLowering.scala
[decisions]: mem-evolution.md#decisions
