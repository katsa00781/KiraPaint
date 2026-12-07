## Application Building Context

Read the following files in order before implementing
or making any architectural decision:

1. `context/project-overview.md` — product definition,
   goals, features, and scope
2. `context/architecture.md` — system structure,
   boundaries, storage model, and invariants
3. `context/ui-context.md` — theme, colors, typography,
   and component conventions
4. `context/code-standards_1.md` — implementation rules
   and conventions
5. `context/ai-workflow-rules_1.md` — development workflow,
   scoping rules, and delivery approach
6. `context/progress-tracker.md` — current phase,
   completed work, open questions, and next steps

Update `context/progress-tracker.md` after each
meaningful implementation change.

**Mandatory session-end rule:** before ending every work
session (or when the user says the session is over), update
`context/progress-tracker.md` — even if nothing was completed:

- Current Phase and Current Goal reflect the real state
- Completed / In Progress list every subtask touched this session
- Open Questions and Architecture Decisions include anything new
- Session Notes: date, what was done, what is half-finished,
  and the exact next step to resume with

Do not report the session as finished until this update is saved.

If implementation changes the architecture, scope, or
standards documented in the context files, update the
relevant file before continuing.
