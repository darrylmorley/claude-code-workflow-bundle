---
name: workflow-setup
description: Add the build-and-verify workflow files to the current repo, namely REVIEW.md, a verify skill, a feature map, and the .claude/check.sh that the user-level Stop hook runs. Use when the user asks to set up the workflow, add a verify skill or a REVIEW.md, or onboard a repo.
disable-model-invocation: true
effort: high
---

Goal: give this repo a fast, reliable definition of "works" that agents can run and grade
against. Fit everything to the repo: read its CLAUDE.md, its package or build files, its CI
config and its existing tests first. Templates are in this skill's `templates/` folder.
Change what's there rather than replacing it.

Create or update the following:

1. **`.claude/check.sh`** (executable): the quick end-of-turn check that the user-level Stop
   hook runs whenever there are uncommitted changes. Use typecheck, lint and fast tests, and
   aim for under about 60 seconds. Leave out the slow end-to-end suite; that belongs in the
   verify skill. Run it once to confirm it passes on a clean tree. If it doesn't pass, tell
   the user instead of weakening it.

2. **`.claude/skills/verify/SKILL.md`**, based on `templates/verify-SKILL.md`: how to build
   and launch the real app and use it.
   - Web: Claude in Chrome or the built-in browser.
   - macOS or desktop apps: computer use.
   - CLIs: run the binary.
   - Workers or APIs: `wrangler dev` or a local server plus curl.

   It runs the feature map, not just the unit tests. Before writing it, check that every
   command in it actually works, then stress-test it by running it a few times. It's the
   smoke test, so it has to be reliable. In a monorepo, put a verify skill next to each app
   (`<app>/.claude/skills/verify/`) rather than one at the root.

3. **`REVIEW.md`** at the repo root, based on `templates/REVIEW.md`. Keep it short. Fill in what failure looks
   like in this particular repo, the paths to skip, and the areas of high risk.

4. **`docs/FEATURES.md`**: the feature map. One row per user-visible behaviour, with columns
   for where it lives, how to reach it, and the expected result. Build it from the code and
   README, and mark rows you inferred but couldn't confirm.

5. Add `BLOCKERS.md` to `.gitignore`. If the repo is on GitHub and has no PR template, add
   `.github/pull_request_template.md` with **Summary**, **Testing** (how it was verified),
   **Risk** and **How to revert** sections.

6. **`.claude/skills/steward/SKILL.md`** (GitHub repos only): house rules for the `/ship` and
   `/steward` watch. For example: run `.claude/check.sh` before each push; escalate rather than
   fix anything touching payments, auth or other sensitive code; never edit CI config to make a
   check pass. Keep it short. The watch reads it from the working directory. Don't add
   `PreToolUse` or `PermissionRequest` hooks on shell commands to the repo's
   `.claude/settings.json`: the watch won't start if there is one. If one already exists,
   point it out to the user.

7. **The repo's CLAUDE.md**: remove IMPORTANT, MUST, CRITICAL, ALWAYS and NEVER used as
   emphasis, and rewrite step-by-step checklists as goals, unless the order really matters.
   Show the user the diff rather than applying it silently. Suggest they also run
   `/doctor prompt-audit`.

Finish with a short summary listing each file, what check.sh runs and how long it took, and
anything you couldn't verify. Remind the user to commit these files themselves: `/ship` won't
commit changes to `CLAUDE.md`, `REVIEW.md`, `.claude/` or `.github/`.
