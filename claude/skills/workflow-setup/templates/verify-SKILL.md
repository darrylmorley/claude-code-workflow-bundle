---
name: verify
description: Build, launch and exercise the real app to confirm a change works, grading the result against docs/FEATURES.md and the spec's acceptance criteria. Use after building a feature, before /code-review or /ship, or when asked to verify, smoke test or check that the app works.
effort: high
---

Goal: evidence that the change works the way a user would experience it, not just that the
unit tests pass.

## Boot
<!-- Exact, tested commands. Keep this fast and reliable: it's the smoke test. -->
1. Build: `...`
2. Launch: `...`
3. Ready when: `...` (e.g. the URL responds, or the window titled X is open)

## Exercise
- Changed behaviour: for each acceptance criterion in the spec (`docs/specs/<slug>/02-spec.html`),
  reach it the way a user would and check the expected result.
- Regression smoke: the rows of `docs/FEATURES.md` marked `smoke`.
- Tool: <!-- Claude in Chrome / built-in browser / computer use / CLI / curl -->

## Tests
- Full suite: `...`
- End-to-end: `...`
- Don't skip, sleep or retry flaky tests. Find the cause, or delete the test and record why.

## Report
A pass/fail table for each criterion and feature-map row, with evidence (output, screenshot
or log line). List what you couldn't check and why. Stop and report after three failed fix
rounds.
