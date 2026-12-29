---
name: amend
description: Adds a requirement change to the documents of a task that already has an sdlc plan. Keeps all existing text, marks the lines the change replaces, adds new phases for sdlc:implement and lists follow-ups.
when_to_use: Use only when the user says the requirements of a task with an sdlc plan changed, or asks to amend its plan. Needs implementation-plan.md from sdlc:plan. Do not use for a new task, for planning from scratch, or for implementing.
argument-hint: "<what changed> [source: person, ticket comment or link] [feature name | path to .ai/dev/<name>/]"
allowed-tools: Read, Glob, Grep, AskUserQuestion, ToolSearch, WebFetch, Bash(git status:*), Bash(git log:*), Bash(git branch:*)
---

# Amend

Add a requirement change to the sdlc documents of a task. The documents keep their history: add text, never rewrite it. `sdlc:implement` then picks the change up as new phases.

Do not code, plan from scratch or review.

## Preconditions

- `implementation-plan.md` exists. If not, stop. Point to `sdlc:plan` and pass the change as notes.
- No phase is `[in progress]`. If one is, ask: finish it first, or amend now.

## Inputs

Arguments: $ARGUMENTS

1. The change: what changed. Required. If missing, ask.
2. The source: who or what asked for it, e.g. a person, a ticket comment or a link. Optional.
3. The directory: the path in the arguments, else `.ai/dev/<name>/` for the given name or the current branch.
4. Read there, if present: `context-discovery.md`, `implementation-plan.md`, `implementation-summary.md`, `implementation-review.md`.
5. If the ticket is reachable, read it. Otherwise use what discovery recorded from it. Note the parts that contradict the change.
6. Check whether the task's branch is already merged. If it is, the new work needs a new branch.

## Process

1. **Impact.** List every existing line, in any section, that states the old requirement. Names and titles that only mention it stay as they are.
2. **Search.** Find code, tests, test data and docs built on the old requirement, in every repository the plan touches. They become steps of the new work.
3. **Q&A.** Ask only what blocks the new work. Max 4 questions, each with a recommended answer and a short reason.
4. **Write.** Use the formats in `${CLAUDE_PLUGIN_ROOT}/skills/amend/template.md`.
   - Id: `A<n>`, the next number in the plan's `## Amendments`, else `A1`.
   - Append ` (superseded by A<n>)` to each line from the Impact list. Change nothing else in it. In a table row, put it inside the last cell.
   - Discovery: add the amendment and its reference.
   - Plan: add the amendment and one or more phases after the last one. Follow the Plan rules of `${CLAUDE_PLUGIN_ROOT}/skills/plan/SKILL.md`, so each new phase states its `Gate`. Run its Pre-flight on the new phases. Set `Status: draft`.
   - Lane: a `fast` task becomes `full` when the amendment brings the plan past 2 phases or adds a Core change. Record it in the amendment entry. Leave the plan's `Lane` line as it is.
   - Security review: check the amendment as the Security review line section of the plan skill says. Record the result in the amendment entry. `yes` in the entry or in the plan means the review runs.
   - Summary, if present: add the decision, the new phases and the follow-ups. Set its status to `in progress`.
   - Review: leave it as it is.
5. **Approve.** Show a short summary, at most ~15 lines: per file what was added and which lines were superseded, the Q&A decisions, core changes, unconfirmed assumptions, the lane and the security review line. Ask with `AskUserQuestion`: approve, change or stop.
   - On change: apply it, log it per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`, show only what changed, and ask again.
   - On approve: set the plan to `Status: approved`.
   - On stop: leave the plan as `draft` and say so. `sdlc:implement` does not run a draft. Log it with `Trigger: stop`, per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
6. **Hand-off.**
   - Suggest `sdlc:implement` with the plan path and the branch, then `sdlc:review`, then `sdlc:submit` to create or update the MR/PR.
   - If the review has open fix batches, say so.
   - If the ticket contradicts the change, draft its update text in chat.

## Rules

- Add only. Never delete or reword existing text. Allowed: new lines and sections, the superseded suffix and the status lines.
- One amendment per run. Ids never change. Every document it touches gets the same id and date.
- Never edit source files, tests or the ticket. Never commit.
- Every question goes through `AskUserQuestion`.
- Free-text feedback during this stage is logged the same way. See `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
- Short and plain. Technology agnostic.
