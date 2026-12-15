---
name: impl-plan
description: Write an implementation plan for an approved spec as an HTML page, with mockups, data-flow diagrams and the key code snippets worth reviewing. Use after /spec is approved, ideally in a fresh session, or when the user asks for an implementation plan.
argument-hint: <path to docs/specs/<slug>/>
effort: medium
---

Goal: a plan the user can review in a few minutes. It should show the decisions that matter
before any code is written.

Read every HTML file in $ARGUMENTS (the options page and the spec), plus the code they touch.

Write `<that folder>/03-plan.html`: one self-contained HTML file with inline CSS and
inline-SVG or HTML diagrams. Include:

- **Approach**: a short summary, and how each acceptance criterion will be met.
- **Mockups**: for anything with UI.
- **Data flow**: a diagram of how data moves through the change, including new or changed
  schemas, APIs and state.
- **Key snippets**: only the code worth reviewing ahead of time, such as interfaces,
  migrations, tricky logic or security boundaries. Skip the boilerplate.
- **Files touched**: grouped by area.
- **Verification**: which tests get added (end-to-end and property tests where they fit) and
  how the verify skill or the feature map will exercise the feature.
- **Risks and human checkpoints**: carried over from the spec.

Open the file and ask the user to approve it.

Once it's approved, tell the user how to start the build: a new session, `/effort low` (or
`medium` if the spec left a lot open, since higher effort makes Claude fill gaps with its own
assumptions; use `high` for bug fixes in older, tangled code), the
spec and plan paths, and a `/goal` built from the acceptance criteria. Write out that `/goal`
line for them to paste, for example:
`/goal all acceptance criteria in docs/specs/<slug>/02-spec.html are met and .claude/check.sh passes`
