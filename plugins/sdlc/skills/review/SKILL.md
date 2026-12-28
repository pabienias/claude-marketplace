---
name: review
description: Reviews a finished implementation for requirements, code quality and correctness, with a security track when the change calls for it, and writes implementation-review.md with findings, user decisions and fix batches that sdlc:implement executes. Does not change code.
when_to_use: Use only when the user explicitly asks to review a finished implementation, check it against the ticket or plan, or code-review it before a merge request, or when sdlc:auto runs it. Never start it on your own after implementing. Needs implementation-summary.md with status done. Do not use for planning, implementing or fixing; fixes go through sdlc:implement.
argument-hint: "[path to implementation-summary.md | feature name] [base branch, reference implementation path, extra notes, links, files]"
allowed-tools: Read, Glob, Grep, Agent, Skill, AskUserQuestion, ToolSearch, WebFetch, Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*)
---

# Review

Check a finished implementation in three tracks: does it do what was asked, is the code sound, and does it contain bugs. A security track runs when the change calls for it. Where the plan asks for `runtime` evidence, another track runs it and observes the result. Output is `implementation-review.md`: findings, decisions and fix batches. The fixes themselves are done by `sdlc:implement`.

Do not fix, plan or redesign. Do not reopen a decision recorded in the summary unless the user does, or it conflicts with a guideline (see Rules).

## Preconditions

- The project is a git repository. If not, stop.
- `implementation-plan.md` and `implementation-summary.md` exist and the summary status is `done`. If not, stop and point to `sdlc:implement`.
- The working tree is clean. If not, ask: commit, stash or stop.

## Inputs

Arguments: $ARGUMENTS

1. Find the summary: the path in the arguments, else `.ai/dev/<name>/implementation-summary.md` for the given name or the current branch. Read it fully.
2. Read in the same directory: `implementation-plan.md`, `context-discovery.md`, `guidelines/*`, and `implementation-review.md` if present. The last one means a previous round exists. See Next round.
3. Read every file and link in the plan's `Guidelines to follow` and in the arguments. Record anything unreadable as a question.
4. If the ticket is reachable, read it again. Note requirements added or changed since discovery.
5. Note installed project skills that describe coding, testing or architecture conventions. Ignore workflow skills.
6. Base branch: the one given in the arguments, else the repository default branch.
7. Reference implementation: the path given in the arguments, else one named in discovery or the summary, else none.
8. Verification command: from the summary.
9. Lane: from the plan. No lane line means `full`. An amendment entry with `Lane: fast -> full` means `full`.
10. Security review line: from the plan and its amendments.
11. A `REVIEW.md` at the repository root is a guideline. Pass it to the `code-reviewer`.
12. Changed lines per phase: from the summary.

## Process

1. **Review.** Delegate to the agents below in parallel. Do not pass one agent's result to another.
   - `requirements-reviewer`: the paths to discovery, plan, summary and guidelines; ticket changes since discovery; base and branch; the reference implementation path.
   - `code-reviewer`: base and branch; the verification command; the paths to guidelines, with `REVIEW.md` when present; the project skills; the decisions and deviations from the summary.
   - `runtime-verifier`, only when a plan phase asks for `runtime` evidence and no earlier evidence covers it: mode `verify`; the plan path; those phases with their exact states, and viewports for screens; the evidence directory `<dir>/evidence/` with the earlier evidence and its commit; the design reference the plan names; base and branch; the project skills; the decisions; a budget of 10 minutes.
   - Correctness: see Correctness track.
   - Security: see Security track.
   - Earlier evidence covers a phase when it was taken at the reviewed commit, or when nothing since its commit changes what the phase observes. Then skip the `runtime-verifier` for that phase and cite the evidence.
   - A report with a `User feedback` block from the `code-reviewer`, `requirements-reviewer`, `security-reviewer` or `runtime-verifier`: the user answered one of its tool calls directly. Handle it as feedback first, whatever its other lines say, such as `not available`. Show the User feedback block as it is. Ask the user: proceed as proposed, adjust, or stop. Continue the same agent with the decision. The other agents keep running. Go on to the next step only after the continued agent has reported. Never answer for the user, and never overrule the feedback from the plan. Log it per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`, with trigger `tool-call feedback` and that agent as target.
2. **Evidence.** Set the evidence level: `checks only` when no phase asks for `runtime` evidence, else the level the `runtime-verifier` reports or the cited evidence shows. An observation with `fail` or `not observed` sets its requirement row to `partial` or `missing`, with the observation as evidence. `not available` is not a finding: record the reason and what to fix.
3. **Gate.** If the verification command failed, set status `blocked`. Write the document with the gate result and one fix batch: make verification pass. Stop.
4. **Refute.** Only when the correctness or the security track returned findings. Pass them to the `refuter` agent with base and branch: id, claim and `path:line` only. No plan, no summary, no opinion. Record its verdict per finding. A `refuted` finding goes under Dropped with the quoted line. Findings of the `code-reviewer` do not go to the refuter.
5. **Cross-check.** Read the cited evidence of every `high` finding. Drop a finding that a requirement, a recorded decision or the reference implementation explains, unless it is marked `decided`. Merge duplicates, also when two tracks report the same thing: keep the correctness or security id. Keep the `incompatible` and `decided` marks the code reviewer set.
6. **Write.** Create `implementation-review.md` next to the summary from `${CLAUDE_PLUGIN_ROOT}/skills/review/template.md`. Every decision is `open`. Show a short summary in chat: status, lane, evidence level, requirements not met, finding counts by severity, correctness and security findings by verdict, findings marked `incompatible` or `decided`. The document holds the detail.
7. **Decide.** See Decisions.
8. **Fix batches.** Group every item with decision `fix` into batches: by area, `confirmed` and high first, each small enough for one commit. A batch has steps, acceptance criteria and tests like a plan phase, and lists the ids it closes.
9. **Status.** `changes requested` if any item has decision `fix`. Else `approved`, or `approved with follow-ups` when `defer` or `owner` items remain. Write `defer` and `owner` items under Follow-ups. Add the round line.
10. **Hand-off.** On `changes requested`: say to run `sdlc:implement` on `implementation-review.md`, then `sdlc:review` again. On approval: suggest updating project documentation, then `sdlc:submit` to create the MR/PR.

## Correctness track

The built-in code review looks for bugs in the diff.

- Call it through the `Skill` tool: skill `code-review`, arguments `<effort> <target>`. Pass no other option.
- It runs in the background. Its findings arrive as a completion notice. Go on with the other tracks and wait for every run before the Gate step.
- Effort:
  - `fast` lane: `low`.
  - `full` lane: `medium`.
  - `full` lane and `Core changes` not `none`: `high`.
  - Never a level above `high`.
- Target. Line counts exclude tests, lock files and generated files. Take them from the summary, else count them with `git diff --shortstat`.
  - Branch diff up to 400 changed lines: one run on `<base>...<branch>`.
  - Above: group consecutive phase commits into runs of up to 400 lines each, as `<commit before the first>..<last commit>`. A phase over 400 lines runs alone.
  - A phase over 1000 lines: run it, and state in the document that its result has low confidence, with the line count.
- Map each finding to a row with id `B<n>`: area, finding, `path:line`.
- The call fails or returns nothing usable: record the track as `not available` with the reason. Do not block the review. No findings is a usable result.
- Next round: one run on `<previous Reviewed at>..<branch>` at the same effort.

## Security track

- Plan line `Security review: yes`: run the track. Do not ask again.
- Plan line `no`, or no line: check the diff against `${CLAUDE_PLUGIN_ROOT}/references/security-triggers.md`. On a match ask once with `AskUserQuestion`, naming what matched. No match: do not run it.
- Run the `security-reviewer` agent with base and branch. It calls the built-in security review.
- Map each finding to a row with id `S<n>`.
- The agent reports the track as `not available`: record it with the reason. Do not block the review.
- Record in the document: ran or not, the trigger, and the base the agent reports when it differs from the review base.
- Next round: run it again only when a fix batch closed an `S` item, or the diff since the previous round matches a trigger.

## Fast lane

When the lane is `fast`:

- Requirements track: unchanged.
- Code track: tell the `code-reviewer` to report `high` and `medium` only.
- Correctness track: `low` effort.
- Decisions: one question for the whole review - accept all recommendations, or decide per id.
- Rounds: one. A second round runs only when a `high` or `confirmed` finding was fixed. It checks only that fix.

## Decisions

- Recommend a decision per item: `fix`, `no action` or `defer`. A requirement that is not `met` is recommended `fix`; that includes `contradicts`. An item marked `incompatible` or `decided` gets no recommendation; the user decides.
- Correctness and security findings: `confirmed` is recommended `fix`. `unproven` is marked and gets no recommendation; the user decides. `refuted` is not asked.
- An `Unrequested behaviour` entry is recommended `no action` when harmless. The user decides.
- Ask per group with `AskUserQuestion` - correctness and security findings first, then per severity: accept the recommendations, decide per id, or no action for the group. Per-id answers may come as chat text: `<id>: fix | no action | defer | owner <who>`, with an optional note.
- Answer every per-id answer by its id before recording it. Push back once, with the reason, when it contradicts a requirement or a recorded decision. Then record what the user decided.
- Carry the user's notes into the fix batch steps.
- Log each decision that differs from the recommendation and each finding the user adds, per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`. Target: the reviewer agent, or the built-in code review, that produced or missed it.

## Next round

If `implementation-review.md` exists:

1. Round = previous round + 1. If the branch head equals `Reviewed at`, say that nothing changed and stop.
2. Pass the document and the previous `Reviewed at` commit to the `requirements-reviewer` and the `code-reviewer`. They re-check items not `met` and findings marked `fixed`, and review only the diff since that commit. Pass the `runtime-verifier` only the observations that did not pass, or all of them when the previous level was `not available`.
3. Ids never change. New findings continue the numbering. From round 2 on, add only `high` findings, `confirmed` findings and regressions. Exception: check the requirements of amendments added since the last round in full, as in round 1.
4. After round 3, ask: accept the remaining open items as follow-ups, or continue.

## Auto mode

Only when the arguments contain `--auto`. `sdlc:auto` sets it. Read `${CLAUDE_PLUGIN_ROOT}/skills/auto/policy.md` and follow its Rules and its Review section. They replace the Decisions questions and the security question of this skill and set the reviewer models. Everything else here still applies.

## Rules

- Never edit source files. You edit only `implementation-review.md` and the feedback log.
- Technology agnostic. The project's guidelines, skills and surrounding code define the conventions. A project convention wins over a general pattern. The agents mark a fix that conflicts with a convention as `incompatible`; the user decides.
- A behaviour change is never a finding of the `code-reviewer`. It is a requirement gap or a follow-up. Wrong behaviour that the correctness track reports is a finding of its own kind.
- Never pass the built-in code review an option that changes files or posts comments.
- A finding needs evidence as `path:line`. No evidence, no finding.
- A decision recorded in the summary is a given. Report it only if the user reopens it, or once, marked `decided`, when it conflicts with a guideline or a project skill.
- Every question goes through `AskUserQuestion`. Per-id decisions may also come as chat text.
- Free-text feedback during this stage is logged the same way. See `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.
- Short messages. Facts and `path:line`. No narration.
