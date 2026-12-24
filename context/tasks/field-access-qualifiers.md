# Struct field access qualifiers and module visibility

## Metadata

- **Owner:** The Author
- **Status:** design
- **Kind:** feature
- **Priority:** unassigned
- **Created:** 2026-12-24
- **Target Branch:** unassigned
- **Depends on:** [Modules, package root, and source inclusion](modules.md)
- **External Reference (optional):** none

## Execution Checklist

1. [ ] **design** — Define public, private and protected field access using module scopes.
2. [ ] **planned** — Approve the syntax, defaults and constructor access rules.
3. [ ] **planned** — Enforce access for source and native structs.
4. [ ] **planned** — Verify visibility within and across module boundaries.

## Tags

- modules
- structs
- visibility

## Problem

A module needs to expose a type while keeping control of its representation.
[Struct declarations](../../modules/mmlc-lib/src/main/scala/mml/mmlclib/ast/types.scala)
carry visibility, but individual fields have no access qualifier. For example, callers
can read a [native array's backing pointer](double-and-n-body.md#native-array-ownership)
and supply it to the field constructor.

## Outcome

Support public and private struct members. Protected members make the representation
opaque outside the parent scope. Callers can name and pass the visible type, but only
code within its parent scope can access those members.

## Scope

Cover field declarations, field selection and access to generated constructors,
including constructors used as values. Apply the same visibility rules to native
and source structs. Keep [pointer ownership](pointer-ownership.md) independent of access.

## Plan (Approval Gate)

Use the hierarchy and name resolution supplied by [Modules](modules.md) to identify
the parent scope. Define how private and protected access differ for nested modules,
which qualifier applies by default, and how a constructor reflects hidden fields.

Implementation depends on Modules and requires approval.

## Verification

- Exercise public, private and protected access from the defining scope, nested
  modules and sibling modules, including modules assembled from separate files.
- Show that a caller outside the parent scope can use an opaque type through public
  operations without reading its protected fields or bypassing access via a constructor.
- Check that permitted access inside the parent scope still obeys ownership rules.

## Risks / Notes

The [declaration visibility rules](../../docs/language-reference.md#visibility) describe
protected declarations in terms of related modules. Specify the parent scope for
protected fields separately. Use the
[intrinsic array cases](intrinsic-arrays.md#native-array-ownership-failures) to check
the boundary around backing storage.

## Signoff

- Workstream signoff: pending.
- Tracked item completion: pending.
- Commit authorization: not granted.

## Task Working Memory

Use a visible struct with a protected data field to map permitted access across the
module tree. Settle private access and constructor visibility against that example.
