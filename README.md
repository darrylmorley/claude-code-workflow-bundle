# Claude Code feature workflow

A setup for Claude Code that follows the practices the Claude Code team describes on
claude.dev. Features go through six stages:

Explore → Spec → Plan → Build → Verify → Ship

You approve the spec, the plan and the merge. `GUIDE.md` walks through each stage step by step.

## What's in the bundle

| File | What it does |
|---|---|
| `claude/CLAUDE.md` | Rules for every repo: give goals not steps, check once at the end, stop after 3 failed fix rounds, the flaky-test rule, `BLOCKERS.md`, approval points |
| `claude/skills/explore` | `/explore`: an HTML grid of about six options with trade-offs |
| `claude/skills/spec` | `/spec`: interviews you, then writes an HTML spec with acceptance criteria and a feature map |
| `claude/skills/impl-plan` | `/impl-plan`: an HTML implementation plan |
| `claude/skills/workflow-setup` | `/workflow-setup`: sets up a repo with `check.sh`, a verify skill, `REVIEW.md`, a feature map and a PR template |
| `claude/hooks/stop-check.sh` | Stop hook: when Claude finishes with uncommitted changes, it runs the repo's `.claude/check.sh`. If that fails, Claude has to fix it, up to 3 rounds |
| `install.sh` | Installs all of the above into `~/.claude` |
| `GUIDE.md` | Step-by-step instructions for the workflow |

## Install

You need Claude Code, `jq` (`brew install jq` on macOS) and git. It works on macOS and Linux.

```bash
unzip claude-code-workflow-bundle.zip
cd claude-code-workflow-bundle
bash install.sh
```

The installer:
- copies the four skills to `~/.claude/skills/`, backing up any skills with the same names
- copies the hook to `~/.claude/hooks/` and adds it to the `Stop` hooks in
  `~/.claude/settings.json`; your other settings and hooks are kept
- adds the rules to `~/.claude/CLAUDE.md` as a marked block, so your existing content stays.
  Re-running it replaces that block rather than adding a second copy
- saves backups of everything it changes in `~/.claude/backups/workflow-install-<date>/`

The hook runs each repo's `.claude/check.sh`, so only use Claude Code with it in repos you
trust.

Then restart Claude Code. Type `/` and you should see `/explore`, `/spec`, `/impl-plan` and
`/workflow-setup`.

## First steps

1. Open Claude Code in a repo and run `/workflow-setup`. Review what it creates, then commit
   it yourself, because `/ship` won't commit `.claude/`, `CLAUDE.md`, `REVIEW.md` or
   `.github/` changes.
2. Run `claude update`, then `/doctor prompt-audit` to clean up outdated instructions in your
   CLAUDE.md files.
3. Try the workflow on a small feature, following `GUIDE.md`.

## Make it yours

- `~/.claude/CLAUDE.md`: change the approval list (payments, customer data, production...)
  to whatever is risky in your work.
- The `REVIEW.md` that `/workflow-setup` creates in each repo: fill in what failure looks like
  in that repo.

## Uninstall

1. Delete the four skill folders and `~/.claude/hooks/stop-check.sh`.
2. Remove the `stop-check.sh` entry from `Stop` in `~/.claude/settings.json`.
3. Delete the block between the `claude-code-workflow` markers in `~/.claude/CLAUDE.md`.
