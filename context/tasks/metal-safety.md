# Metal safety

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** CORRECTNESS
- **Priority:** unassigned
- **Created:** 2026-12-27
- **Target Branch:** unassigned
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **design** — Review this inventory and settle what the compiler checks, what a native
   declaration states, and what the C code must guarantee.
2. [ ] **planned** — Agree on the declaration syntax and a migration plan for existing `@metal` code.
3. [ ] **planned** — Implement the checks and close or document each case below.
4. [ ] **planned** — Verify each case with a program that must be rejected and one that must compile.

## Tags

- native-types
- ownership
- arrays

## Problem

The compiler cannot see inside a `@metal:ffi` function. The declaration says whether the
result is allocated, and nothing else about storage. The borrow checks therefore guess what
the C code does. Some guesses accept programs that read freed memory. Others reject
programs that are correct.

## Outcome

A native declaration states enough about storage for the compiler to check every MML
caller. The remaining duties of the C code are few and documented. A program that breaks
none of them never reads freed memory.

## Scope

- In scope: `@metal:ffi` functions, `@metal:repr` types, callbacks passed to C, function
  values that come from C, and C callers of a library built with `-x lib`.
- Out of scope: borrow checks between MML functions, and symbol collisions, which
  [module naming](module-name-collisions.md) covers.

This work follows two others: making MML itself safe, and moving runtime code from C to MML.
Each C function that becomes MML code is one the compiler can check.

## Current rules

- **Raw pointers are trusted.** The compiler does not track a `RawPtr`, a `CharPtr` or a
  similar pointer that C returns. MML cannot read through one. Tracking them would reject
  ordinary programs, because nothing tells a window handle from a pointer into an array.
- **Native structs cannot hold arrays.** Copying the struct would copy the array, and the
  struct may have no destructor, so the array would have no single owner.
- **A native call may replace any element** of the arrays it receives, and may call any
  function it receives. Both end earlier element borrows.
- **An array, string or function that C returns is borrowed**, unless the declaration has
  `mem=alloc`. It may share storage with the arguments and with other native results.

The [memory model](../../docs/memory-model.md#array-element-borrows) documents these rules.

## Inventory

Each program was checked with the compiler that has the rules above. Where the C code is
not shown, assume the behavior in the description.

### Accepted, and can read freed memory

1. **A stale pointer passed back to C.** This is the cost of trusting raw pointers.

   ```mml
   let p = data xs.[0];   // fn data(s: String): CharPtr
   xs.[0] = "new";
   show p;                // C reads the freed string
   ```

2. **An array rebuilt from a pointer.** `ys` is `xs` again, and the compiler sees two arrays.
   The freed string is read by MML code.

   ```mml
   let ys = array_of (view_of xs);   // through struct View { p: RawPtr }
   let old = xs.[0];
   ys.[0] = "new";
   println old;
   ```

3. **C keeps an array or a callback** and uses it during a later call.

   ```mml
   keep poke;           // poke replaces xs.[0]
   let old = xs.[0];
   run_kept ();
   println old;
   ```

4. **C passes one callback to another.** The write in the second one is missed.

   ```mml
   both { h: Unit -> Unit -> let old = xs.[0]; h (); println old; } { xs.[0] = "new"; };
   ```

5. **An array owned by an opaque element.** Replacing the element frees the array.

   ```mml
   let ys = items_of_first ts;   // ts: Array Table, where Table is an opaque heap type
   ts.[0] = new_table ();
   println ys.[0];
   ```

6. **C returns an array that is an element of another array it stores.** Replacing that
   element frees the returned array. The memory model states that the compiler assumes C
   does not do this.

7. **An element of a native array returned by a recursive function.** The result of the
   recursive call loses its borrow. Direct calls keep it.

   ```mml
   let s = find (n - 1);   // returns (stored ()).[0]
   ys.[0] = "new";         // ys = stored ()
   println s;
   ```

8. **A native function value that consumes its argument.** The type `String -> Int` does not
   say that the string is consumed, so the caller uses and releases it again. A function read
   from a native array is rejected for this reason. One returned directly is not.

9. **Callbacks of a library built with `-x lib`.** The contract of a callback parameter is
   inferred from the callers in the same module. C callers are not among them.

10. **A module that reaches array slots only through function values from C.** The borrow
    analysis skips a module in which no function of its own can borrow or replace a
    non-scalar element. Function values that C supplies do not count, so the last line is
    not reported. This affects arrays of functions, of structs that hold functions and
    nested arrays of functions. An unrelated function over `Array String` in the module
    makes the compiler report it.

    ```mml
    let g = first ();     // fn first(): Array (Int -> Int) -> String
    let t = toucher ();   // fn toucher(): Array (Int -> Int) -> Unit
    let s = g fs;
    t fs;
    println s;
    ```

19. **C returns its own argument, and the argument is released first.** The compiler knows that
    the result can share storage with `t`, but does not refuse the result when `t` is released.
    The same happens with a `String`.

    ```mml
    fn same(a: Array String): Array String = @metal:ffi;;   // returns a unchanged
    let a = (let t = [int_to_str 1]; same t);               // t is freed here
    println a.[0];                                          // reads the freed string
    ```

### Accepted, and leaks

11. **A native struct without a destructor that owns a field**, such as
    `type Named = @metal:repr { name: String }` built from a new string.
12. **A string returned by a native function value.** The caller never releases it, even when
    the function behind the value allocated it.

### Rejected, although correct

13. **A native function that only reads an array.** `count xs` ends every element borrow of
    `xs`, because the declaration cannot say that C does not write.
14. **An unrelated string from C.** Writing to any native array ends its use, because all
    native results count as one piece of storage.
15. **A write through a nested array from C.** After `let row = first_row xs`, writing
    `row.[0]` ends the use of `row` itself.
16. **An array in a native struct.** The ban is a limitation, not part of the model.
17. **A raw pointer read from a struct that C returns**, when the struct also holds a string,
    an array or a function. Such a struct can be part of an array element, and the pointer
    keeps its borrows. With only scalar fields beside it, the pointer is trusted.

    ```mml
    let p = v.p;        // v: View from C, struct View { p: CharPtr, s: String }
    xs.[0] = "new";
    show p;             // rejected; accepted when `s` is an Int
    ```

18. **Functions passed to C in a struct or an array.** The call counts as running every
    function of that type that the module uses as a value, not only the ones passed.
    `fire (Handler hello)` ends a borrow of `xs` when another function of the module passes
    `poke`, which writes `xs`, to C.

### Not verified

- A function that C supplies and a module `let` holds may lose its tie to its argument.
- A function parameter of a callback stands only for MML callers.

### Holes in the escape rule

The [array borrow checker](../../docs/brainstorming/language/array-borrow-checker.md#escapes)
states that nothing that borrows a value can let the borrow escape. MML code is checked.
Native code is not:

- C can keep an array or a function that it borrows, as in entry 3. If a later optimization
  puts such an array on the stack, C holds a pointer to dead memory after the caller returns.
- A value that moves to C counts as escaping. A declaration cannot state that C only uses it
  during the call.

## Open questions

- What does a declaration need to state? The cases above suggest: whether C writes to an
  argument, which argument a result borrows from, and whether C keeps an argument.
- Should a function type state that it consumes a parameter?
- Does an annotation that the compiler cannot verify need a visible mark at the
  declaration, such as an explicit unsafe form?
- Can a native struct hold an array if it must have a destructor and cannot be copied?
- Should `-x lib` require written contracts on callback parameters of public functions?
- Should [`Ptr 'T`](pointer-ownership.md) replace the element-specific raw pointers first?

## Plan (Approval Gate)

No implementation plan exists. The design needs the Author's review first.

Approval: pending.

## Verification

Turn each inventory entry into a pair of compiler tests when its rule is settled. Run the
entries that read freed memory with ASan at `-O0` and `-O3`.

Entries 1 to 8 and 10 to 19 were compiled on macOS arm64. Reviewers ran entries 2, 4, 5, 7,
8 and 19 with C stubs, and ASan reported a use after free. Entries 1, 3, 6, 9, 10, 11 and 12
follow from the accepted programs and the generated code, and were not run with C stubs.

## Risks / Notes

- The compiler does not reject a wrong declaration. A missing `mem=alloc` leaks, and a
  false one frees storage that C still owns.
- [check-command-native-validation.md](check-command-native-validation.md) covers checking
  native symbols and signatures, not storage.

## Signoff

- Workstream signoff: pending.
- Tracked item completion: pending.
- Commit authorization: not granted.

## Task Working Memory

The next action is the Author's review of the inventory and the open questions.
`ArrayBorrowAnalysis.nativeValue`, `unknown` and `nativeStorage` hold the current rules.
