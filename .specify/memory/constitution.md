<!--
Sync Impact Report
Version change: — → 1.0.0
Bump rationale: MAJOR/initial. First constitution for this repo.
Modified principles: none (initial adoption).
Templates/docs requiring sync: none yet.
Prior history: none.
-->

# Authorize Net Plugin Constitution

The rules this project is actually governed by. `/speckit-plan` checks a design
against these before any code is written, which is the difference between a
written-down rule and an enforced one.

**This file is a starting point, not a finished document.** It was generated from
the `Flutter / Dart` profile, which knows the usual gates for this stack and
nothing about what makes *this* project hard. Replace the placeholders, delete
what does not apply, and add the rules you already argue about in review. Use
`/speckit-constitution` to amend it — that keeps the version history and the
propagation checks.

## Core Principles

### I. Spec Before Code (NON-NEGOTIABLE)

Behaviour a maintainer will rely on is specified before it is built. A change to
observable behaviour updates its spec in the same commit.

Every spec lives in `specs/<NNNN>-<slug>/` and carries numbered requirements
(`0002-R5`), so a requirement can be cited from a commit, a test, or a code
comment and still be findable later. Requirement IDs are permanent: renumber
nothing, retire a requirement by marking it superseded.

### II. Every Requirement Names Its Test (NON-NEGOTIABLE)

Each spec has a **Verification** table mapping every requirement ID to a real,
named test. A `—` is the honest answer while a spec is ahead of its code; naming
a test that does not exist is not, because that row reads as proof from then on.

`python3 .specify/scripts/check_verification.py` resolves every row against the
filesystem and fails when a named test is not there. Run it before opening a PR,
and wire it into CI once the tables are populated.

### III. The Gates

No change is done until these pass:

1. `dart format --output=none --set-exit-if-changed lib test`
2. `flutter analyze --fatal-infos --fatal-warnings`
3. `flutter test` and `cd example && flutter test`
4. `python3 .specify/scripts/check_verification.py`
5. `cd example && flutter build apk --debug` and `cd example && flutter build ios --simulator --debug --no-codesign` when a change touches `android/`, `ios/` or the example app: the Dart tests mock the method channel, so only a real build proves the native side still compiles.

All five were run and passed on 2026-12-18 with Flutter 3.50.3.

The native unit tests and the integration test are not gates, because they need
a simulator or emulator, but run them when the native code changes:
`./gradlew :authorize_net_plugin:testDebugUnitTest` from `example/android`,
`xcodebuild test` on the Runner scheme, and
`cd example && flutter test integration_test` on a device.

A gate is never weakened to make a change pass. Every lint relaxation and
coverage exclusion is justified in place, next to the code it applies to.

### IV. (Project-specific principle: to be written)

<!--
  Add the rules that are specific to this project — the ones you would tell a new
  contributor in their first week, and the ones you have already had to explain
  twice. Good candidates:
    - What the test suite must not require (network, credentials, a paid API)
    - Which layer owns what, and what must never reach across
    - A failure mode that has already cost you time
  Delete this section if you have nothing yet, but coming back to fill it in is
  where most of the value of this file is.
-->

## Development Workflow

| Command | Produces |
|---|---|
| `/speckit-specify` | `specs/<NNNN>-<slug>/spec.md` |
| `/speckit-plan` | `plan.md`, checked against this file |
| `/speckit-tasks` | `tasks.md`, tests before code, gates last |
| `/speckit-implement` | the code, ticking tasks off as it goes |
| `/speckit-constitution` | amendments to this file |

`/speckit-specify` decides first whether a change **amends** the spec that
already owns the area or needs a **new** one. Only a new spec gets a branch and
the next four-digit number, and neither is picked by hand. An amendment appends
requirements to the existing spec under the next free ID.

A small amendment — a requirement or two, no design decision — goes straight from
`/speckit-specify` to `/speckit-implement`; its `—` rows are the task list.
`plan.md` is for decisions and `tasks.md` is working state, so neither is owed
for a change that has none of either.

**Auto-commit is off.** Every entry under `auto_commit` in
`.specify/extensions/git/git-config.yml` is `false`. Commits and pushes need
explicit approval, every time — a hook cannot ask for it.

## Governance

This constitution supersedes prose guidance elsewhere in the repo. Where they
disagree, this file wins and the other document should be fixed.

**Amendments** go through `/speckit-constitution`: a semantic version bump, a Sync
Impact Report prepended here, and a propagation check across the templates and any
agent-context file.

**Agent context files** (`CLAUDE.md`, `AGENTS.md`) cite principles by number and do
not restate them. A rule written in two places drifts in one of them.

**Version**: 1.0.0 | **Ratified**: 2026-12-18 | **Last Amended**: 2026-12-18
