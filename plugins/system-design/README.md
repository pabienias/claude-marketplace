# system-design

System design from draft notes: charter, requirements, architecture options, decisions and an independent review in one design document, then a breakdown into development tasks.

## When to use

- A new product or MVP.
- A major extension of an existing system, for example a new core business feature.

Not for a feature or module similar to ones the system already has. That goes straight to the development process.

## Install

```
/plugin marketplace add <path-or-repo-of-this-marketplace>
/plugin install system-design@pb-claude-marketplace
```

## What it produces

All files go to `.ai/design/<system>/`. Nothing else in the repository is touched.

| File | Content |
|---|---|
| `design.md` | Entry point. Summary, Charter, Context, Requirements, Architecture, Next steps. One section per phase, each with a status line. |
| `decisions.md` | One entry per significant decision: context, decision, alternatives with reasons, consequences, status. Append-only. |
| `open-questions.md` | Questions with why they matter and risks as facts, one section per phase. |
| `review.md` | Findings with severity, evidence, amendment, decision and outcome. Done-when check. Round and status. |
| `breakdown.md` | Development tasks in dependency order. The first 2 or 3 in full, the rest as one line each. |
| `inputs/notes-<date>.md` | Notes pasted or given inline, saved verbatim so the design can point to them. |
| `inputs/current-state-<date>.md` | Extension only. Report of the `current-state-analyst` on the code areas you named. |

## Contents

| Component | Type | Purpose |
|---|---|---|
| `system-design:design` | skill | Full run: intake, then `brief`, `requirements`, `architecture` and `review` in order, then amendments, then `breakdown`. Resumes an unfinished design. |
| `system-design:brief` | skill | Readout of the notes, preset proposal, charter Q&A. Writes Charter and Context. |
| `system-design:requirements` | skill | Actors, core operations, features by horizon, quality scenarios, constraints. Writes Requirements. |
| `system-design:architecture` | skill | Drivers, options on a named axis, chosen design, operation paths, technology with alternatives, deferred items. Writes Architecture, Summary, Next steps and decisions. |
| `system-design:review` | skill | Runs the `design-reviewer` agent, records the user's decision per finding, stops. `close` after amendments, `recheck` for an agent re-check. |
| `system-design:breakdown` | skill | Splits an approved design into tasks, each sized for one development cycle. `next` details the following tasks once the earlier ones are done. Writes `breakdown.md`. |
| `system-design:design-reviewer` | agent | Fresh-context, read-only check of the design against charter and requirements. Reports findings with evidence. |
| `system-design:current-state-analyst` | agent | Extension only. Read-only scan of the code areas you named: modules, data, contracts, a similar feature, constraints. Used by `brief`. |
| `references/scan-budget.md` | reference | Read tiers, caps and stop rules for the `current-state-analyst`. |
| `references/presets.md` | reference | The `mvp`, `full` and `decision` presets and the custom rule. Read by `brief` only. |
| `references/design-template.md` | reference | Skeleton of `design.md`: markers, headings, status lines, caps. |
| `references/log-templates.md` | reference | Skeletons of `decisions.md` and `open-questions.md`. |

## Permissions

Skills pre-approve read-only tools, `Agent`, `AskUserQuestion`, `Skill`, `WebFetch` and `ToolSearch`. Writes to `.ai/design/` follow your own permission settings. To reduce prompts, allow `Write(.ai/design/**)` and `Edit(.ai/design/**)`. The agent inherits your settings.

## Flow

`design` runs everything: intake → `brief` → `requirements` → `architecture` → `review` → amendments → `review close` → `breakdown`. Each phase skill also runs alone. It needs the sections before it approved; if they are missing it stops and names the skill to run. Any phase skill runs in revise mode: `<skill> <system> revise <change>`.

Extension: when a source describes a system the design extends, the charter line `Existing system` names it. `brief` then asks where the code is and runs the `current-state-analyst` on the areas you give. `requirements` covers the extension only and lists what must not change. `architecture` is ordered around the change: affected parts, contracts and data, migration, compatibility, rollout order. This works with every preset.

After the design: take the tasks from `breakdown.md` one at a time into the development process, with the task entry and the path to `design.md` as input. When a task shows the design was wrong, revise the design in the owning skill, then run `breakdown <system> next`.

## Rules

- The charter comes first. Presets `mvp`, `full` and `decision` set the depth of every later phase.
- Every question carries a recommended answer. Up to 4 questions per round, rounds capped per preset.
- Sections are drafted to the file during Q&A. Approval flips the status line to `approved`. An interrupted run resumes from the draft.
- Options differ on a named axis. Rejected alternatives and reasons go to `decisions.md`.
- Technology is recommended at charter depth, every pick with one alternative and a reason.
- The reviewer reads only the files. Amendments go through the owning skill. Two review rounds at most unless asked.
- Mermaid diagrams only, at most 12 nodes each. Diagrams do not count toward line caps.
- A PRD is input, never output. Without one, requirements are design-level and the charter says so.
- Every source is passed by the user. To extend an existing system, pass the documents that describe it, name the code areas to read, or both; the charter records them. Nothing in the repository is read unless named.
