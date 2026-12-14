# Implementation Review

Structure of `implementation-review.md`. Keep every section. Write `none` if empty. One line per item. Facts and `path:line`. No code.

```md
# Implementation Review: <feature name> (<ticket key if any>)

- Plan: `implementation-plan.md`
- Summary: `implementation-summary.md`
- Branch: `<branch>` against `<base>`
- Reviewed at: `<commit>`
- Round: <n>
- Lane: fast | full
- Verification: `<command>` - pass | fail
- Evidence: checks only | runtime | runtime with captures | not available: <reason>
- Status: blocked | changes requested | approved | approved with follow-ups

## Requirements
| Id | Requirement | Source | Result | Evidence | Decision | Status |
|---|---|---|---|---|---|---|
| R1 | <requirement or acceptance criterion> | <discovery, plan, ticket or reference> | met \| partial \| missing \| contradicts \| differs \| deviates (<decision>) | `path:line`, observation with capture path, or gap; `searched: <terms and paths>` for partial and missing | - \| open \| fix \| defer \| owner <who> | - \| open \| fixed `<commit>` |

### Unrequested behaviour
- U1 - <observable change no requirement asks for> - `path:line` - Decision: open | fix | no action | defer | owner <who>

## Correctness
- Effort: low | medium | high
- Runs: <target> - <n> changed lines; `low confidence: <n> lines` for a phase over 1000 | not available: <reason>
- Confirmed: <count>

| Id | Area | Finding | Evidence | Verdict | Decision | Status |
|---|---|---|---|---|---|---|
| B1 | <area> | <one line> | `path:line` | confirmed: <failure scenario> \| unproven: <what could not be shown> | open \| fix \| no action \| defer \| owner <who> | open \| fixed `<commit>` \| rejected |

## Security
- Ran: yes | no - <trigger, or `no trigger matched`> | not available: <reason>
- Base: `<base>` | differs: <what the built-in review compared against>

| Id | Category | Finding | Evidence | Verdict | Decision | Status |
|---|---|---|---|---|---|---|
| S1 | <category> | <one line> | `path:line` | confirmed: <exploit scenario> \| unproven: <what could not be shown> | open \| fix \| no action \| defer \| owner <who> | open \| fixed `<commit>` \| rejected |

## Dropped
- <id> - <finding> - refuted by `path:line`: "<quoted line>"

## Findings
| Id | Area | Finding | Evidence | Proposed fix | Decision | Status |
|---|---|---|---|---|---|---|
| H1 | <area> | <one line> | `path:line` | <one line>; `incompatible: <convention>` when the fix conflicts; `decided: <decision>` when a decision conflicts with a convention | open \| fix \| no action \| defer \| owner <who> | open \| fixed `<commit>` \| rejected |

Ids: `H` high, `M` medium, `L` low, `B` correctness, `S` security, `U` unrequested behaviour. Ids never change. New items continue the numbering.

## Fix batches

### Batch N: <title>

Closes: <ids>

**Steps:**
- [ ] <change> - Affected area: <module, area or confirmed path>

**Tests:** <kinds and level expected>

**Acceptance criteria:**
- [ ] <testable, specific criterion>

## Follow-ups
- <id> - <deferred item or owner decision> - <owner>

## Rounds
- Round <n> `<date>` at `<commit>`: <opened> opened, <closed> closed
```
