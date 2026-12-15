---
name: explore
description: Explore design options for a new feature as an HTML page, for example a grid of about six approaches with the trade-offs labelled on each, so the user can pick a direction before any spec is written. Use at the start of a feature, or when the user asks to explore options, brainstorm approaches or see alternatives.
argument-hint: <feature or problem>
effort: low
---

Goal: help the user choose a direction for $ARGUMENTS quickly, from one page they can scan
in a minute or two, not a long document.

First, read enough of the codebase to know what fits: the stack, existing patterns, and the
constraints that would rule some options out.

Write `docs/specs/<feature-slug>/01-options.html`: one self-contained HTML file with inline
CSS and no build step. Include:

- A sentence or two on the problem and what a good outcome looks like.
- A grid of options, about six; fewer if the problem really has fewer. For each: a name, a
  sketch (a small inline-SVG or HTML mockup, a diagram, or a few lines of the key code), its
  trade-offs, a rough size (S/M/L), and its risks.
- Your recommendation and why, kept separate from the grid.

Make the options genuinely different from each other, not variations on one idea. Then open
the file (`open <path>` on macOS), give its path, and ask the user which direction to take.
Hand over to `/spec` once they've chosen.
