---
name: implement
description: Implements an approved implementation plan phase by phase, or the fix batches of an implementation review. Runs a readiness gate and a short Q&A, then for each phase delegates coding to the developer agent, checks the result with the verifier agent, and commits, after user approval where the phase is gated. Tracks progress in the source document and writes implementation-summary.md.
when_to_use: Use only when the user explicitly asks to implement, build or execute an implementation plan, apply the fix batches from sdlc:review, or resume an interrupted implementation, or when sdlc:auto runs it. Never start it on your own after planning or review. Needs implementation-plan.md from sdlc:plan or implementation-review.md from sdlc:review. Do not use for planning, for ad-hoc changes without a plan, or for code review.
argument-hint: "[path to implementation-plan.md or implementation-review.md | feature name] [branch name, extra notes, links, files]"
allowed-tools: Read, Glob, Grep, Agent, AskUserQuestion, WebFetch, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*)
---

# Implement

Turn an approved plan into committed code, one phase at a time. The phase is the unit of work: it is coded, verified and committed as a whole, with the user's approval where it is gated.

Do not plan, redesign or widen the scope. Do not review beyond the phase's acceptance criteria; that is the next SDLC stage.

## Preconditions

- The project is a git repository. If not, stop.
- A phase source exists: `implementation-plan.md`, or `implementation-review.md` with status `changes requested`. If neither, stop and point to `sdlc:plan`.

## Inputs

Arguments: $ARGUMENTS

1. Find the phase source: the path in the arguments. Else, in `.ai/dev/<name>/` for the given name or the current branch, `implementation-review.md` when its status is `changes requested`, otherwise `implementation-plan.md`. Read it fully. The fix batches of a review are its phases.
2. Read, if present in the same directory: `implementation-plan.md`, `context-discovery.md`, `guidelines/*`, `implementation-summary.md`. The last one means a previous run exists. See Resume.
3. Read every file and link in the plan's `Guidelines to follow` and in the arguments. Record anything unreadable as a question.
4. Do not repeat discovery or planning. Treat the plan's Scope, Phases and Acceptance criteria as given.

## Readiness gate

Check in this order. Collect what fails into questions for the Q&A.

1. **Source.** A plan with `Status: draft` is not approved: stop and point to `sdlc:plan`. `approved (auto)` and a plan with no status line count as approved. Every phase or fix batch has steps, acceptance criteria and tests. No phase depends on an Open Question that is not `deferred`, or on an Assumption with `confirmed: no`.
2. **Working tree.** It is clean. If not, ask right away: commit, stash or stop.
3. **Verification command.** Find how the project verifies changes. Look in project docs (`CLAUDE.md`, README, contributing guide), then the manifest or build config (e.g. `package.json`, `Makefile`), then CI config. Prefer one command that runs everything. Never invent or narrow one. If none exists, ask.
4. **Commit convention.** Detect it from repository config or docs, else from recent `git log`. Default: `<type>(<scope>): <summary>`.
5. **Project skills.** Note installed skills that describe coding, testing or verification conventions for this project. Ignore workflow skills.
6. **Branch.** The one given in the arguments, else the plan's `Suggested Branch Name`.

## Q&A and setup

- Ask only what blocks implementation. Do not re-ask what the plan decided.
- For a review source, the review's decisions are given. Ask only if a batch is unclear.
- Ask with `AskUserQuestion`. Max 4 questions per round. Give each a recommended answer with a short reason.
- If an answer is a question, answer it and ask again before recording it.
- Ask about behaviour, data, interfaces and test expectations. Decide naming, file layout and local structure yourself, following repository conventions.
- If nothing blocks, say so in one line and go on. Do not ask permission to skip.
- Show the setup: phase count, lane, gated phases, branch, verification command, commit convention, project skills, decisions. Ask for approval with the gate choice: gates as planned, gate every phase, or gate none. See Gates.
- Log a change the user makes to the shown setup, per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`. Picking a gate choice is not one.
- After approval: check out the branch, or create it from the current one. For a plan source, create `implementation-summary.md` next to the plan from `${CLAUDE_PLUGIN_ROOT}/skills/implement/template.md` and write the lane, the gate choice and the decisions into it. For a review source, reuse the existing summary.
- Baseline: for a plan source, if a phase asks for `runtime` evidence of something visible, run the `runtime-verifier` agent in `baseline` mode before the first phase. Pass: the plan path, those phases with their exact states, and viewports for screens, the evidence directory `<dir>/evidence/`, the project skills and a budget of 10 minutes. A report with a `User feedback` block is handled as feedback first, whatever its other lines say: see Phase loop. Else, on `not available`, record the reason in the summary and go on.

## Gates

A gated phase waits for the user's approval before its commit. An ungated phase commits on verifier `pass`.

- The plan sets the gate per phase: `Gate: yes | no`. A phase or fix batch with no `Gate` line is gated.
- Lane: read the `Lane` line of the plan. No lane line means `full`, and so does an amendment entry with `Lane: fast -> full`. In the `fast` lane no phase is gated.
- The gate choice from the setup overrides both: gate every phase, or gate none.
- An ungated phase still asks the user on: a `blocked` report, a `feedback` report from any agent, any question in a developer report, and verifier `fail` after 2 fix rounds.

## Phase loop

Run phases in plan order. Respect `Depends on`. For each phase:

1. **Start.** Mark the phase `[in progress]`. Show its title, gain and gate in one line. Do not ask.
2. **Develop.** Delegate to the `developer` agent. Pass: the phase text, the decisions, the paths to guidelines, discovery and extra context, the project skills, and the verification command. Use one developer agent per phase. Continue the same agent for fixes and pass it the findings, except where Verify says to start a new one.
   - On `blocked`: show the reason and the proposed alternative. Ask the user to decide. Record the decision in the summary. Continue the agent with it. Log the decision when it differs from the proposed alternative.
   - On `feedback`: the user answered one of the agent's tool calls directly. Show the User feedback block as it is. Ask the user: proceed as proposed, adjust, or stop. Record the decision in the summary as `user: <decision>`. Continue the same agent with it. Never answer for the user, and never overrule the feedback from the plan. Log the feedback.
   - A question, proposal or change you did not ask for in any other report also goes to the user before you answer it.
3. **Verify.** Delegate to the `verifier` agent. Pass: the phase text, the verification command, the guideline paths, the project skills and the decisions. Do not pass the developer's report.
   - On `feedback`, from the `verifier` or the `runtime-verifier`: handle it as a developer `feedback` report and continue that same agent. Log it with trigger `tool-call feedback` and that agent as target. It is not a `fail` and does not count as a fix round. A `runtime-verifier` report with a `User feedback` block is feedback first, whatever its other lines say, such as `not available`, also in `baseline` mode.
   - On `fail`: max 2 fix rounds, then ask the user.
     - Round 1: send the findings to the same developer agent.
     - Round 2: start a new `developer` agent with `model: opus`. Pass what a new developer gets, plus the findings of both rounds, and say that partial changes exist. Use this agent for the rest of the phase.
4. **Approve.** Gated phases only. For an ungated phase show the verifier's verdict and the commit message in one line and go to Commit. Show the developer's report, the verifier's report and the proposed commit message. When captures of the phase exist, open at least one per new state, compare it with the design reference, and say what is not aligned yet. Ask: approve and commit, request changes, or stop.
   - On request changes: send the feedback to the developer. Log it. Go back to Verify.
   - With a review source the user may also choose `auto`: commit the remaining batches without asking while the verifier passes. A `fail` after the fix rounds, a `blocked` report or a `feedback` report still asks.
5. **Commit.** Stage the files from the developer's report. Commit with the approved message, or the proposed one for an ungated phase. One commit per phase.
6. **Record.** Tick the steps and mark the phase `[done]`. Update the summary: status, commit, changed lines of the commit without tests, lock files and generated files, deviations, follow-ups. For a review source, also set the status of every item the batch closes to `fixed <commit>` in `implementation-review.md`, and record the batch under Phases in the summary as `Review <round> / Batch N`.

## Progress markers

Only these change in the plan or review file:

- Phase or batch heading suffix: `### Phase N: <title> [in progress]`, then `[done]`.
- Steps: `- [ ]` to `- [x]`.
- In the review file also: the `Status` of a closed item to `fixed <commit>`.

## Resume

If the plan has markers or the summary exists:

1. Show what is done and where it stopped.
2. If a phase is `[in progress]`, run `git status`. With uncommitted changes, ask: continue the phase with them, discard them, or stop. Tell the developer that partial changes exist.
3. Continue the loop from the first phase not `[done]`.

## Completion

1. Set the summary status to `done`. Complete Follow-ups.
2. Show the summary in a few lines.
3. Suggest the next step: `sdlc:review`. For a review source, say to run `sdlc:review` again.

## Auto mode

Only when the arguments contain `--auto`. `sdlc:auto` sets it. Read `${CLAUDE_PLUGIN_ROOT}/skills/auto/policy.md` and follow its Rules and its Implement section. They replace the setup approval and the gates of this skill. Everything else here still applies.

## Rules

- No assumptions. A gap in the plan or a `blocked` report goes to the user. Never resolve it silently.
- Never edit source files yourself. Code changes go only through the `developer` agent. You edit only the plan or review markers, item statuses, the summary and the feedback log.
- Stay in scope. Only the current phase. Anything else noticed goes to Follow-ups.
- A line marked `(superseded by A<n>)` no longer applies. Leave it out of what you pass to the agents.
- Technology agnostic. Follow the guidelines the plan names and the patterns in the repository.
- Verification is the project's own command, run verbatim by the agents.
- Brief the `runtime-verifier` with explicit states, viewports, the design reference and a budget. Never ask for every screen at every viewport, and never point it to a previous run's method.
- Every question and approval goes through `AskUserQuestion`.
- Free-text feedback during this stage is logged the same way. See `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
- Short messages. Show the agents' reports as they are. Do not narrate.
