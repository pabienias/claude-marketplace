# Auto mode policy

Applies when a stage skill runs with `--auto`. It replaces the approvals of that skill. Everything else in the skill still applies.

## Rules

- Decide by this policy. Ask the human only for an escalation listed here. Ask with `AskUserQuestion`.
- Record every decision the policy makes in `.ai/dev/<name>/auto-run.md` as `<stage> - auto: <decision> (<rule>) - if wrong: <what breaks>`. Record every escalation with its answer.
- Escalations stay in `auto-run.md`. `feedback.md` gets an entry only when the answer rejects or changes what was proposed, or the human corrects an auto decision. See `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
- Never drop an item silently. `no action` is a human-only decision.
- Never merge. Never push to the target branch.
- A case this policy does not cover is an escalation.
- Always escalate, in any stage, before:
  - a destructive action
  - a security-sensitive change the plan does not name
  - a side effect outside the repository, other than the push and the draft MR/PR of Submit
- Do not ask whether to go on to the next stage. `sdlc:auto` decides that.

## Context discovery

- Ask every question the skill asks. This stage is where the human gives context.
- Write the file without approval.
- Lane: take the lane the skill sets. Log it with its reason.
- Escalate: none beyond the questions.
- `Not ready for planning` stops the run.

## Plan

- Q&A: ask only about scope, behaviour and Core changes that discovery does not decide. For every other question take the recommended answer and record it under Assumptions as `confirmed: auto`. If nothing is left to ask, skip the Q&A without asking.
- Security review line: a trigger match means `yes` without a question. Log it with the trigger.
- Escalate when any of these is true. Show the plan summary once and ask: approve, request changes, or reject.
  - `Core changes` is not `none`.
  - An assumption is `confirmed: no`.
  - An open question is not `deferred`.
  - A plan file already exists.
  - The plan has more than 5 phases. Offer the split.
- Otherwise set `Status: approved (auto)`.

## Implement

- Setup: show it in one message. Do not wait for approval.
- Gates: none. Verifier `pass`: commit with the proposed message. Do not ask.
- Escalate:
  - the working tree is not clean
  - no verification command is found
  - a `blocked` report, a `feedback` report from any agent, or any question in a developer report
  - verifier `fail` after 2 fix rounds

## Review

- Run `requirements-reviewer` and `code-reviewer` with `model: opus`.
- Correctness track: effort by lane, as the skill sets it.
- Security track: plan line `no` and the diff matches a trigger: run it without a question. Log it with the trigger.
- Decisions:
  - requirement not `met`: `fix`
  - finding `H` or `M`: `fix`
  - finding `L`: `defer`
  - finding `B` or `S`, `confirmed`: `fix`
  - finding `B`, `unproven`: `defer`
  - `Unrequested behaviour` entry: `defer`
- Evidence `not available` is not a failure. Record the reason.
- Escalate:
  - an item marked `incompatible` or `decided`
  - a finding `S` that is `unproven`
  - status `blocked`
  - a `feedback` report from any agent
  - an item reported `not fixed`, or the same finding open in two rounds
  - round 3 ends with a `fix` decision open

## Submit

- Create the MR/PR as a draft. Do not ask for approval of the title and description.
- If an MR/PR for the branch exists, update its description.
- Escalate:
  - the working tree is not clean
  - no CLI or tool can create the MR/PR. Give the final text.
