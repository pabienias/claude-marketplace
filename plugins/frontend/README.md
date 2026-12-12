# frontend

Frontend engineering rules for coding agents: code structure, components, data and business logic, hooks and server/client rendering.

## Install

```
/plugin marketplace add <path-or-repo-of-this-marketplace>
/plugin install frontend@pb-claude-marketplace
```

## Contents

| Component | Type | Purpose |
|---|---|---|
| `frontend:react` | skill | Rules for React code: precedence, conflict handling, workflow, principles, structure, components, data logic, rendering mode, hooks. Fires on React work; not on style, copy, rename or config edits. |
| `skills/react/references/server-first.md` | reference | Server and client components (R2-R12). Read when the project has server components or server rendering. |
| `skills/react/references/runtime.md` | reference | Context, performance and errors (X, F, E). Read when adding context, memoization, lazy loading or error handling. |
| `skills/react/references/tests.md` | reference | Tests (T). Read when writing or changing tests. |

## Rules

- Project rules come first, per topic. Project rules include project skills and plugins enabled for the project.
- Conflicts with consistent code patterns: follow the pattern, ask once before structural changes, report when asking is not possible. Bug rules always apply.
- Rule IDs are stable. Plans and reviews cite them. When a rule is removed, retire its ID; never renumber or reuse IDs.

## Evals

Cases in `evals/`: `no-trigger`, `client-first`, `server-first`, `conflicts`, `view-model`. Each builds a small fixture repo with `scaffold.sh`. Run from the marketplace root:

```
claude plugin eval ./plugins/frontend --model sonnet --scaffold --allow-tools Edit Write --no-publish --max-cost-usd 1 -j 2
```

Runs with and without the plugin by default. Add `--ablation none` to score the trigger checks, `--runs 3` for steadier results. Results go to `evals/results/` (gitignored).
