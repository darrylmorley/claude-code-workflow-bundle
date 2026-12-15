# Claude Code feature workflow

Explore → Spec → Plan → Build → Verify → Ship.

You approve the spec, the plan and the merge. Claude never merges.

Based on the Claude Code team's posts on claude.dev ("Spending your effort", "Unhobbling agent
harnesses", "How the Claude Code team thinks about verification", "Solving code review at
Anthropic", "The work after you open a PR") and Anthropic's article on turning ideas into
agents. Writing specs and plans as HTML is the one part none of these sources cover.

---

## Set up a repo (once per repo)

1. Open Claude Code in the repo and run `/workflow-setup`. It creates:
   - `.claude/check.sh`: a quick check (typecheck, lint, fast tests) that runs automatically
     whenever Claude finishes with uncommitted changes
   - `.claude/skills/verify/SKILL.md`: how to build, launch and use the real app
   - `REVIEW.md`: what `/code-review` should look for in this repo
   - `docs/FEATURES.md`: the feature map, listing each user-visible behaviour with how to
     reach it and the expected result
   - `.claude/skills/steward/SKILL.md`: house rules for the `/ship` watch (GitHub repos)
   - `.github/pull_request_template.md`: if the repo is on GitHub and doesn't have one
   - `BLOCKERS.md` in `.gitignore`

   It also suggests removing IMPORTANT/MUST-style wording from the repo's CLAUDE.md, and
   shows you the changes as a diff rather than applying them.
2. Read what it made, especially the verify skill and REVIEW.md. Fix anything it got wrong.
3. **Commit these files yourself.** `/ship` won't commit changes to `CLAUDE.md`, `REVIEW.md`,
   `.claude/` or `.github/`.
4. Run `claude update`, then `/doctor prompt-audit` to audit the repo's instructions. Start
   with whichever repo has the longest CLAUDE.md, or the most IMPORTANT/MUST lines.
5. GitHub repos you'll use `/ship` on:
   - Protect the main branch so merging needs a PR.
   - Make the checks you care about required in CI, because the watch's commits skip git hooks.
   - Leave auto-merge off if you want to be the one who merges.

---

## 1. Explore

- **Session:** any
- **Effort:** low (the skill sets this)

```
/explore <the idea>
```

Claude writes `docs/specs/<feature>/01-options.html`, a grid of about six distinct approaches
with mockups, trade-offs, size and risks, plus its recommendation. Pick a direction.

## 2. Spec (your approval)

- **Session:** same as step 1
- **Effort:** medium (the skill sets this)

```
/spec <feature or path to the options page>
```

1. Claude interviews you about the gaps (scope, edge cases, failure behaviour, risky actions).
   Answer until the questions stop changing anything.
2. It writes `docs/specs/<feature>/02-spec.html`, containing:
   - the goal and the reasons for it
   - what's in scope and what's out
   - numbered **acceptance criteria** (the definition of done)
   - a **feature map**
   - **human checkpoints** for anything touching payments, customer data, production, or
     anything else that can't be undone
3. It also adds the new rows to `docs/FEATURES.md`.
4. A fresh subagent reads the spec as if it were the builder and points out anything
   ambiguous. Claude fixes those points.
5. **Read the spec and approve it.** Nothing gets built before this.

## 3. Plan (your approval)

- **Session:** new (`/clear` or a fresh `claude`)
- **Effort:** medium (the skill sets this)

```
/impl-plan docs/specs/<feature>/
```

1. Claude writes `03-plan.html`, containing:
   - the approach, mapped to each acceptance criterion
   - mockups
   - a data-flow diagram
   - only the code snippets worth reviewing
   - the files it will touch
   - how it will verify the work (end-to-end and property tests)
   - risks
2. **Read the plan and approve it.**
3. Claude gives you a `/goal` line to paste into the build session.

## 4. Build

- **Session:** new
- **Effort:** low

```
/effort low
Build docs/specs/<feature>/ — read 02-spec.html and 03-plan.html.
/goal all acceptance criteria in docs/specs/<feature>/02-spec.html are met and .claude/check.sh passes
```

What happens automatically:
- **Checks:** when Claude finishes with uncommitted changes, `.claude/check.sh` runs. If it
  fails, Claude gets the output and has to fix it. After 3 failed rounds it stops and hands
  back to you.
- **`/goal`:** keeps Claude working until the condition is met or impossible. A small model
  judges the condition, and its tokens are billed on top.
- **`BLOCKERS.md`:** if Claude is blocked (a missing file, broken credentials, a decision
  that's yours to make), it writes the problem here and carries on with whatever isn't blocked.

Choosing the effort level:
- **Low:** the default here. It works because the spec is tight, and higher effort means
  Claude makes more assumptions on your behalf.
- **Medium:** if the spec left a lot open.
- **High:** for bug fixes in older, tangled code.

Review the result for the gist: is it the right thing? Iterate at low effort if not.

## 5. Verify

- **Session:** same as step 4
- **Effort:** high (`/verify` sets it; give `/code-review` the level directly)

```
/verify
/code-review high
```

1. `/verify` launches the real app and works through each acceptance criterion and the
   smoke-test rows of the feature map. It uses Chrome for web apps, computer use for Mac
   apps, and the binary or curl for CLIs and workers. It reports pass or fail with evidence.
2. `/code-review` reviews the change against `REVIEW.md`. It's a single reviewer, so don't
   stack more on top.
3. For auth, payments, customer data or other sensitive changes, also run `/security-review`.
4. Rounds: after the first round, review only the new diff. If problems remain after 3 rounds,
   step back and reconsider the approach.

## 6. Ship (your approval: the merge)

- **Session:** same as step 5
- **Mode:** auto mode

```
git status            # check what's about to be committed
/ship
```

1. `/ship` commits, pushes, opens the PR and runs `/code-review`.
2. It then watches the PR for up to 7 days, fixing failing CI, merge conflicts and review
   comments. It pushes at most 3 times per issue, then reports what it tried.
3. It runs on your machine, so keep the session open and the Mac awake. If you want to keep
   working on the branch meanwhile, use a separate worktree.
4. Outside auto mode it stops at every prompt. In bypass-permissions mode it won't watch.
5. **You merge.**

For a PR you've already opened: `/steward <PR#>` runs only the watch, with no review first.
Stop it with `/steward stop`.

---

## How effort works in the skills

`/explore`, `/spec`, `/impl-plan`, `/workflow-setup` and each repo's `verify` skill set
their own effort level: low, medium, medium, high and high. A skill's level lasts only for
the turn it runs in, then the session drops back to whatever you set with `/effort`. So the
only manual `/effort` left is `low` before the build.

The skill's level overrides your `/effort` but not the `CLAUDE_CODE_EFFORT_LEVEL`
environment variable, so leave that variable unset. Model isn't set anywhere, so every step
runs on your session's model.

## Rules that apply everywhere

These live in `~/.claude/CLAUDE.md`.

- Describe the goal, the reasons and the done criteria. Only give steps when the order
  matters.
- Check once at the end, not after every step.
- Stop after 3 failed fix rounds and explain what was tried.
- Use subagents only when work splits by context, never as a requirement.
- Don't stop to confirm routine steps, but always stop at the approval points.
- Never skip, sleep or retry a flaky test. Find the cause, or delete the test and write
  down why.
- Prefer end-to-end, property and differential tests.
- Every commit message ends with `Verified: <how>` (or `Verified: none`).
- If work looks shallow, raise the effort before adding instructions. Don't use IMPORTANT or
  MUST.

## Keeping it tuned

- When the same review comment shows up on 2 or more PRs and can be spotted from a diff, fix
  it at the source: REVIEW.md, CLAUDE.md, a skill, a hook or a lint rule.
- When review misses something, ask what the model didn't have in front of it.
- Rerun `/doctor prompt-audit` after big CLAUDE.md or skill changes.

## Where things live

| What | Path |
|---|---|
| Global rules | `~/.claude/CLAUDE.md` |
| Skills | `~/.claude/skills/{explore,spec,impl-plan,workflow-setup}/` |
| Check hook | `~/.claude/hooks/stop-check.sh` (registered as a Stop hook in `~/.claude/settings.json`) |
| Per-repo files | `.claude/check.sh`, `.claude/skills/verify/`, `.claude/skills/steward/`, `REVIEW.md`, `docs/FEATURES.md` |
| Specs and plans | `docs/specs/<feature>/01-options.html`, `02-spec.html`, `03-plan.html` |
