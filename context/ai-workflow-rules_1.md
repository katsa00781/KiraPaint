# AI Workflow Rules

## Approach

Build KiraPaint incrementally using a spec-driven workflow with Claude Code
in the project folder. The context files define what to build, how to build
it, and the current state of progress. Always implement against these specs —
do not infer or invent behavior from scratch. When Windows 11 Paint behaviour
is the reference, describe the expected behaviour in the relevant context file
before implementing it. Build and test from the command line with
`xcodebuild`; Xcode is used for running and debugging.

## Scoping Rules

- Work on one feature unit at a time
- Prefer small, verifiable increments over large
  speculative changes
- Do not combine unrelated system boundaries in a
  single implementation step

## When to Split Work

Split an implementation step if it combines:

- 2D canvas/engine changes and 3D scene changes
- A new tool and changes to the undo stack or bitmap engine
- Behavior not clearly defined in the context files

If a change cannot be verified end to end quickly,
the scope is too broad — split it.

## Handling Missing Requirements

- Do not invent product behavior not defined in the
  context files
- If a requirement is ambiguous, resolve it in the
  relevant context file before implementing
- If a requirement is missing, add it as an open question
  in `progress-tracker.md` before continuing

## Protected Files

Do not modify the following unless explicitly instructed:

- `KiraPaint.xcodeproj/project.pbxproj` — the project uses folder-synchronized groups; add files to folders instead of editing the project file
- `Resources/Assets.xcassets/*` — icons and app icon assets
- Signing and entitlements settings (`*.entitlements`)

## Keeping Docs in Sync

Update the relevant context file whenever implementation
changes:

- System architecture or boundaries
- Storage model decisions
- Code conventions or standards
- Feature scope

## Before Moving to the Next Unit

1. The current unit works end to end within its defined scope
2. No invariant defined in `architecture.md` was violated
3. `progress-tracker.md` reflects the completed work
4. `xcodebuild -scheme KiraPaint -destination 'platform=macOS' build test` passes
