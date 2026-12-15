# How I work

These apply in every repo. A repo's own CLAUDE.md wins where they disagree.

## Feature workflow

New features go through: explore → spec → plan → build → verify → ship.
The `/explore`, `/spec` and `/impl-plan` skills cover the first three. Specs and plans are HTML
files in `docs/specs/` so they're quick to review. Treat the spec's acceptance criteria and
feature map as the definition of done.

I approve the spec, the plan and the merge. Don't move past those points without me.

## Building

- Work toward the goal and the acceptance criteria. Choose the steps yourself unless the spec
  says the order matters.
- Check once, at the end, against the acceptance criteria. Don't add check-your-work passes
  after every step; they add cost without catching more.
- If a check still fails after three rounds of fixes, stop and tell me what you tried and what
  you think is wrong. By then the approach usually needs a human rethink, not another variation.
- Use subagents when the work splits into parts that need separate context, or needs a wide
  search. For small tasks they only repeat work you've already done.
- Don't stop to ask me to confirm routine steps, or to check in halfway through work the spec
  already covers. Do still stop at the approval points listed here.
- When running without me watching, write anything that blocks you (missing files, broken
  credentials, tools that fail silently, decisions that are mine to make) to `BLOCKERS.md` at
  the repo root, then carry on with whatever isn't blocked. Otherwise I won't find out until I
  come back to a stalled or half-finished run.
- Get my explicit approval before anything that touches payments, customer data,
  production data or infrastructure, and before anything else that can't be
  undone.

## Tests

- Don't skip a flaky test, add sleeps to it, or rerun it until it passes. Find the root cause.
  If you can't, delete the test and record why in the commit message.
- Prefer end-to-end tests to more unit tests that mirror the code. Add property tests
  (round-trip, invariants, idempotency) and differential tests (old code as the oracle) where
  they fit: their edge cases don't share the blind spots of whoever wrote the code.
- End each commit message with a `Verified:` line saying how the change was checked (which
  tests, the verify skill, a manual check), or `Verified: none`.

## Review

- `/code-review` reads `REVIEW.md` at the repo root. Use one reviewer, not a stack of them.
- Also run `/security-review` on changes to auth, payments, customer data or other
  sensitive areas.
- After the first review round, re-review only the new diff. If problems keep coming after
  three rounds, step back and reconsider the approach.
- When the same review comment shows up on two or more PRs and can be spotted from a diff,
  suggest a fix at the source: REVIEW.md, CLAUDE.md, a skill, a hook or a lint rule. When review
  misses something, ask what the model didn't have in front of it, and fix that.
