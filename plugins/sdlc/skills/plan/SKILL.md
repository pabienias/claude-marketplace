---
name: plan
description: Creates a phased implementation plan from the context discovery result. Runs a short Q&A to remove assumptions, then writes implementation-plan.md.
when_to_use: Use when the user wants an implementation plan for a ticket, task or feature, or asks to plan the work, break it into phases or steps, or prepare it for implementation. Needs context-discovery.md from sdlc:context-discovery. Do not use for gathering context, writing code or implementing.
argument-hint: "[path to context-discovery.md | feature name] [extra notes, links, files]"
allowed-tools: Read, Glob, Grep, Agent, AskUserQuestion, WebFetch, Bash(git branch:*)
---

# Implementation Plan

Turn discovered context into a plan of small, reviewable phases. Output is the input for implementation.

Do not write code. No function bodies, signatures or snippets. Pseudocode only when a concept is hard to explain otherwise. File paths are allowed under the rule in Plan rules.

## Inputs

Arguments: $ARGUMENTS

1. Find `context-discovery.md`: the path in the arguments, else `.ai/dev/<name>/context-discovery.md` for the ticket key, name or current branch. Read it fully.
2. If it does not exist: stop. Tell the user to run `sdlc:context-discovery` first. Do not plan from scratch.
3. Read every extra file or link in the arguments. Record anything unreadable as an open question.
4. Do not repeat discovery. Treat its Confirmed Facts, Constraints and Likely Impacted Areas as given.

## Readiness gate

Read `Planning Readiness` in the discovery file.

- `Ready for planning`: go on.
- `Partially ready`: go on. Copy its assumptions, risks and open questions into the plan. Resolve as many as possible in Q&A.
- `Not ready for planning`: stop. List the missing inputs and questions. Suggest re-running discovery. Continue only if the user explicitly overrides, and then mark every dependent item as an assumption.

## Lane

Read the `Lane` line in `Planning Readiness`. No lane line means `full`.

- `fast`: at most 2 phases. Skip the Q&A without asking.
- Escalate to `full` when the plan needs more than 2 phases or Core changes is not `none`. Then run the Q&A. Say so in the summary.

## Process

1. **Summarize.** Give 3-5 bullets: the goal, scope, and what you take from discovery.
2. **Close scan gaps.** Skip this if impacted areas are already known. If a gap remains, delegate to the `codebase-context-scanner` subagent with the exact question and paths. Ask the user first if the scan would be broad. Use the result as notes only.
3. **Q&A.** See below.
4. **Security review line.** See below.
5. **Draft.** Read `${CLAUDE_PLUGIN_ROOT}/skills/plan/template.md` and build the plan with it.
6. **Pre-flight.** See below.
7. **Review and write.** See Output.

## Q&A

- Start from the discovery Open Questions and Assumptions. Do not re-ask what discovery already confirmed.
- Ask 3-5 questions per round. Group related ones.
- Ask a question only when its answer does not depend on another question still open in the same round. A dependent question waits for the next round.
- Give each question a recommended answer with a short reason, so the user can approve or override. Check it against the guidelines first. If it deviates from one, say so and name the guideline.
- If an answer is a question, answer it and ask again before recording it.
- Cover what is still unknown: scope boundaries (MVP vs later), main flows, data, integrations, edge cases and failures, non-functional needs, test expectations, rollout.
- Ask where the guidelines are (coding, architecture, testing) if discovery did not find them. Do not assume them. Record them under Guidelines to follow.
- After each round, list the decisions made.
- Stop when you can write the plan with no hidden assumptions, or when the user says to wrap up. Unresolved items go to Assumptions or Open Questions.
- If context is already complete, propose skipping Q&A. Skip only if the user agrees.

## Security review line

Decides whether `sdlc:review` runs a security review. Applies in both lanes.

1. Read `${CLAUDE_PLUGIN_ROOT}/references/security-triggers.md`. Check the scope against it.
2. A trigger matches: ask with `AskUserQuestion` whether the security review runs. Name the trigger. Recommend `yes`.
3. No match: do not ask. The line is `no`.
4. Write the line under Planning Basis with the trigger or the reason.

## Plan rules

- Business language. Say what the user or system gains, not how to code it.
- Each phase is a small, independently reviewable and testable increment. Order phases by dependency.
- Each phase has its own acceptance criteria. They must be testable and specific. Where useful, trace them to requirements from discovery.
- Each phase states its evidence. `checks`: the verification command and the tests are enough. `runtime: <what to observe>`: the phase changes something a running system shows, such as a screen, an interface response, stored data or a call to another system. Name each state to observe. For a screen, also name the viewports and, when a design exists, the design reference per state. Then add the criterion that the screen matches the reference by design properties.
- Core changes: list every change to a public contract, an integration with another system or dependency, and data or schema. Write `none` if there are none.
- Each phase states `Gate: yes | no`. A gated phase waits for the user's approval before its commit. `yes` when the phase touches a Core change, has `runtime` evidence for a screen, or depends on an assumption with `confirmed: auto`. Otherwise `no`.
- Each phase states expected tests (kinds and level), not test code. Plan to extend an existing test only if discovery or a scan confirmed it covers that path. Otherwise plan the first test for it.
- Steps are plain items inside a phase. Name the affected area for each step.
- Paths: name a file or directory only if discovery or a scan confirmed it exists. Mark a file that does not exist yet as `new`. If a step touches many files, name the directory or module. Never guess a path.
- Placement: where a step fixes a file location, a module boundary or naming, follow the guidelines. A deliberate deviation goes under Assumptions with its reason and the guideline it departs from (confirmed: no until the user confirms it).
- Scale to the task. A small change is 1-2 phases. An end-to-end feature is 4-5.
- A plan that needs more than 5 phases: propose splitting the work into separate tasks, each with its own merge request. The user decides.
- Stay in scope. No refactors or adjacent work unless the feature requires them (or user asks explicitly).
- Facts and instructions. Reasoning only where it is needed to understand a decision.
- Be technology and framework agnostic. Follow the guidelines the user pointed to.
- Add a diagram only if it clarifies something text cannot.

## Pre-flight

Check the draft yourself before writing it. No agent. A check fails when:

- **Coverage:** a requirement or acceptance criterion from discovery maps to no phase criterion and is not under Out of scope.
- **Reverse coverage:** a phase or step traces to no requirement.
- **Vague wording:** a step or criterion uses "handle", "support", "improve", "edge cases", "as needed", "etc." or "TBD" without saying what exactly.
- **Verifiable criteria:** a criterion names no observable result, or no way to check it (a test or a runtime state).
- **Dependencies:** a `Depends on` reference does not exist, or the phase order contradicts it.
- **Phase order:** a phase changes or removes something shared while the steps that adapt its consumers are in a later phase, or its tests need behaviour a later phase builds.
- **Unresolved inputs:** a phase depends on an open question that is not `deferred`, or on an assumption with `confirmed: no`.
- **Lane:** a `fast` plan has more than 2 phases or a Core change.
- **Completeness:** a phase has no `Evidence` or no `Gate`, or the plan has no `Security review` line.

Fix what you can before writing. What remains goes to Open Questions or Assumptions.

## Output

Do not show the full plan in chat. The user reviews it in the file.

1. Use the directory of `context-discovery.md`. If it is not in `.ai/dev/`, use the ticket key, else the user's name, else the current branch name.
2. The path is `<dir>/implementation-plan.md`. If the file exists, ask first: overwrite it, or revise it instead. Do not write before the answer.
3. Write the plan to the file with `Status: draft`.
4. Show a short summary in chat, at most ~20 lines:
   - Path, phase count and lane. Say when the lane escalated to `full`.
   - Phases: one line each, title, gain and gate.
   - Security review: as in the plan.
   - `Pre-flight: pass`, or the list of what remains.
   - Key decisions from Q&A.
   - Core changes: as in the plan's Core changes section.
   - Unconfirmed assumptions, top risks, open questions.
5. Ask with `AskUserQuestion`: approve, request changes, or reject.
6. On changes: apply them to the file, show only what changed, and ask again.
7. On approve: set `Status: approved`.
8. On reject: leave the file as `draft` and say so. `sdlc:implement` does not run a draft.

## Revising an existing plan

On revise, read the existing plan and the new context. Propose only the changes, apply them after approval, and keep unchanged parts as they are. Keep its status unless the user rejects the changes.

## Feedback log

- Log `request changes` and `reject` from Output, and a later revise that corrects the plan, per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
- Free-text feedback during this stage is logged the same way.

## Guideline attachments

Only if a topic is too detailed for the plan but needed for implementation (for example an interface contract or data notes), create `<dir>/guidelines/<topic>.md`. Link it from the plan. Do not create attachments in advance. No code.

## Auto mode

Only when the arguments contain `--auto`. `sdlc:auto` sets it. Read `${CLAUDE_PLUGIN_ROOT}/skills/auto/policy.md` and follow its Rules and its Plan section. They replace the Q&A scope and the approval of this skill. Everything else here still applies.
