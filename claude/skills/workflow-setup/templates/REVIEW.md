# Review guide

## What failure looks like here
<!-- One line per area, specific to this repo. Examples:
- Core logic: it shows users wrong results (bad parsing, calculation or detection)
- Docs: it lies
- Config/routing: it misroutes
- Data: stored formats or public APIs change without a migration
- Secrets or customer data end up in logs, errors or client bundles
- Payments, billing or permissions logic changes without a test that covers it
-->

## Report
- Bugs, security problems, data loss, and departures from the spec's acceptance criteria.
- Missing tests for new behaviour, preferring end-to-end or property tests.
- Tests that were skipped, given sleeps or retries, or weakened to make them pass.
- When a bug is one instance of a class, name the class so every instance gets fixed.

## Don't report
- Style the linter or formatter already enforces.
- Personal preferences about naming or structure.
- Findings already raised in an earlier round.
- No more than 3 nits; drop the rest.

## Skip these paths
<!-- generated code, vendored deps, lockfiles, fixtures, build output -->

## Evidence
Every finding needs a file:line and a concrete scenario where it fails, not a guess from a
name. Leave out anything you can't support with one.

## Summary
Start with a count of findings. If there's nothing to fix, say so plainly.

## Rounds
After the first round, review only the new diff, starting with whether earlier findings were
fixed. After three rounds with problems remaining, ask the author to step back and reconsider
the approach rather than listing more fixes.
