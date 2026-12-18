# Specs

This project is developed spec-first. Behaviour a maintainer relies on is written
down here **before** it is implemented, and every requirement names the test that
proves it.

The point is not ceremony. It is that six months from now, "why does it work this
way?" has an answer you can read, and a test that fails if someone changes their
mind without changing the spec.

## The loop

| Step | Command | Produces |
|---|---|---|
| 1 | `/speckit-specify <description>` | `spec.md` — numbered requirements |
| 2 | `/speckit-plan` | `plan.md` — the design, checked against the constitution |
| 3 | `/speckit-tasks` | `tasks.md` — ordered, tests before code, gates last |
| 4 | `/speckit-implement` | the code, ticking tasks off as it goes |

`/speckit-specify` allocates the next number and creates the branch, so neither is
picked by hand. `/speckit-constitution` amends the rules in
[`.specify/memory/constitution.md`](../.specify/memory/constitution.md).

### Most changes are amendments

That table is the path for a **new** spec. A change to an area a spec already
owns goes *into that spec* — `/speckit-specify` decides which before it allocates
anything, and for an amendment it allocates nothing:

| Size | Path |
|---|---|
| A requirement or two, no design decision | `/speckit-specify` → `/speckit-implement`. The new `—` rows are the task list. |
| A design decision is being made | `/speckit-specify` → `/speckit-plan` (appends a dated section to `plan.md`) → `/speckit-tasks` → `/speckit-implement` |
| No spec owns the area | The full loop above, with a new number |

New requirements take the next free ID in the spec they join. IDs are never
renumbered or reused.

You do not have to use the commands — a spec written by hand in the same format is
a spec. They exist so the parts people forget (the numbering, the Verification
table, running every gate) are not the parts you have to remember.

## The Verification table is checked, not trusted

Every requirement names the test that proves it, or an honest `—`. In a `Draft`
spec a bare `—` is work in progress: the checker lists it and does not fail, so a
spec can be reviewed before its tests exist. Once a spec is `Accepted`, a `—`
needs a reason and counts against the budget.
A table like that rots in the one way you cannot see by reading it: **rename a
test and the row still looks like proof.** So:

```sh
python3 .specify/scripts/check_verification.py
```

resolves every row against the filesystem and fails when a requirement has no row,
a row names a requirement that does not exist, a cited path is missing, or a named
test is not in the file it points at.

Its budgets in `.specify/verification.json` are **ratchets** — lowering one never
fails, raising one is a deliberate edit visible in the diff.

## Anatomy of a spec

Each spec is a directory, `specs/NNNN-slug/`:

| File | What it is |
|---|---|
| `spec.md` | **What and why** — context, requirements, non-goals, Verification, open questions |
| `plan.md` | **How** — the design and the trade-offs taken |
| `tasks.md` | Ordered work items, ticked off as they land. Working state — git-ignored, gone once the change merges. |

Requirement IDs are `<SPEC>-R<n>` — `0002-R5` is the fifth requirement of spec
0002. They are permanent: never renumbered, retired by marking superseded. Grep is
the traceability tool; there is nothing to install.

## Index

| # | Spec | Status |
|---|---|---|
| [0001](0001-recreate-plugin/spec.md) | Recreate the plugin on the current Flutter template | Accepted |
