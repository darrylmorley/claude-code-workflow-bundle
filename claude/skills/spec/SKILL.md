---
name: spec
description: Turn a chosen direction into a feature spec by interviewing the user, then write it as an HTML page with goals, reasons, acceptance criteria and a feature map. Use after /explore, or when the user asks to spec, scope or define a feature.
argument-hint: <feature, or path to the options page>
effort: medium
---

Goal: a spec good enough that a fresh agent with no context could build $ARGUMENTS and grade
the result against it. The user approves it before anything is built.

## 1. Interview

Read the options page if there is one (`docs/specs/<slug>/01-options.html`) and the relevant
code. Then ask the user about what's missing, using AskUserQuestion in rounds of up to four
questions. Don't ask what the code or sensible defaults already answer. Cover:

- what the feature is for and who it's for, and why it's worth doing now
- what's explicitly out of scope
- edge cases and failure behaviour
- anything that can't be undone, or touches payments, customer data, production data or
  infrastructure: each of these needs a human checkpoint written into the spec

Stop once the answers would no longer change the spec.

## 2. Write `docs/specs/<slug>/02-spec.html`

One self-contained HTML file. Describe the goal, not the steps:

- **Goal and reasons**: what this achieves and why.
- **Scope**: what's in, and what's out.
- **Acceptance criteria**: a numbered list, each one observable and testable. These are the
  definition of done.
- **Feature map**: a table with one row per user-visible behaviour, with columns for where it
  lives (screen, route, command or shortcut), how to reach it (selector, path or keys), and the
  expected result. Verification agents use it as a script and a marking rubric.
- **Human checkpoints**: actions that need the user's approval during the build.
- **Constraints**: only where the order or the method genuinely matters.
- **Open questions**, if any remain.

Also add or update the repo-level `docs/FEATURES.md` feature map with the new rows.

## 3. Reader-test it

Start a general-purpose subagent with only the spec's path and this brief: "Read this spec as
the engineer who has to build it. List anything ambiguous, contradictory, or that you'd have
to guess at. Don't suggest features." Fix what it finds, or take it to the user if it's their
call.

Then open the file and ask the user to approve it. Don't start building. The next step is
`/impl-plan` in a new session.
