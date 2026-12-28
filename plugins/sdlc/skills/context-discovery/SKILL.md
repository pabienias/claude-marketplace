---
name: context-discovery
description: Gathers and validates context for a task or ticket before implementation planning. Produces context-discovery.md with a planning readiness status.
when_to_use: Use when the user gives a ticket, task or feature description and wants to start work, or asks to prepare, analyze or discover context before planning. Do not use for planning or coding itself, or when the user only asks a question about the code.
argument-hint: "[ticket key | file path | task text] [--fast | --full] [extra context, links, files]"
allowed-tools: Read, Grep, Glob, Agent, ToolSearch, AskUserQuestion, Bash(jq:*), Bash(grep:*), Bash(sed:*), Bash(head:*)
---

# Context Discovery

Collect and validate context for a task. Output is the required input for implementation planning.

You MUST NOT plan. No phases, steps, code, or solution design.

## Inputs

Arguments: $ARGUMENTS

- Task source: pasted text, file path, ticket key or URL.
- For a ticket key or URL: fetch it with an available tool. If none exists, ask the user to paste it.
- Read every file and link the user provides. If one is unreadable, record it under References as unreadable.
- If no task is given, ask for it.

## Source priority

Higher source wins over lower. Flag conflicts between sources.

1. User instructions and context
2. Task or ticket text
3. Files and links given by the user
4. Repository contents
5. Inference (always an assumption)

## Process

1. **Collect.** Read all inputs.
2. **Detect mode.** Check the repository for source code and docs. If it has none or almost none, use greenfield mode: skip step 3, mark Likely Impacted Areas as `unknown (greenfield)`, and focus on goal, scope, constraints, acceptance criteria and open questions.
3. **Scan repository.** If the task text is not enough to locate impacted areas, delegate to the `codebase-context-scanner` subagent. Pass: task summary, key terms, user-given paths. Keep the result as notes only.
4. **Challenge.** Do not accept inputs at face value. Look for:
   - conflicts between sources
   - vague wording (e.g. "improve", "support", "handle")
   - claims the repository or links do not back up (e.g. a named component that does not exist)
   - acceptance criteria that cannot be verified
   - user answers or proposed options that conflict with a guideline
   
   Check what the repository can answer before asking the user.
5. **Check gaps.** Verify each item below is known and not just stated. If not, add it to Open Questions or Assumptions.
   - business goal
   - scope and non-goals
   - acceptance criteria
   - constraints (technical, business, deadline)
   - dependencies and integrations
   - impacted areas
   - conflicting inputs
   - guidelines or specs the work needs (coding, architecture, testing, domain). Read installed project skills that describe conventions first. Do not assume the rest. Ask the user where they are.
6. **Ask.** Ask the user what blocks or weakens planning, including doubts raised in Challenge.
   - Ask with the `AskUserQuestion` tool, not as plain chat text. Use plain chat only when no sensible options exist.
   - Max 4 questions per round (one tool call), ranked by impact on the plan.
   - Ask a question only when its answer does not depend on another question that is still open. A dependent question goes to Open Questions.
   - Prefer confirming questions ("I read X as Y. Correct?") over open ones. Offer likely answers as options and mark the best guess as recommended. The user can always answer with "Other".
   - Check every option against the guidelines before recommending it. If an option deviates from one, say so in its description and name the guideline.
   - If an answer is a question, answer it and ask again before recording it.
   - Asking is mandatory when the task has no acceptance criteria or is too thin to plan from.
   - Never ask what the repository or provided inputs already answer.
   
   Apply the answers and re-check. If the user cannot answer, keep it as an open question. Do not loop.
7. **Set status.** See Planning readiness.
8. **Set lane.** See Lane.
9. **Write.** See Output.

## Planning readiness

- `Ready for planning`: context is enough to plan reliably.
- `Partially ready`: planning can start. Known gaps and assumptions remain. List them.
- `Not ready for planning`: context is too weak or unclear. List missing inputs and the questions to answer.

Status and a short reason are always required.

## Lane

The lane sizes the rest of the flow. It is `fast` only when all of these hold. Otherwise it is `full`.

- Status is `Ready for planning`.
- No open questions. No assumption with `needs confirmation: yes`.
- One repository, one unit or module.
- Every impacted area has confidence `high`.
- No likely core change: public contract, integration with another system, data or schema.
- A similar existing implementation was found.
- Every acceptance criterion is verifiable as written.

`--fast` or `--full` in the arguments forces the lane. Record `forced by user` as the reason. For a forced `fast`, also name the conditions that do not hold.

## Rules

- Facts only in Confirmed Facts. Each fact cites a reference `[n]`.
- References: list every artefact used (tickets, docs, links, files, repositories) once, numbered in order of first use. Answers given by the user in chat are a reference too. For code use `path:line` or a link. Before writing, check that every `[n]` has an entry and every entry is cited.
- Never present an assumption as a fact.
- Do not invent missing information.
- Repository signals are supporting evidence only.
- Be technology and framework agnostic. Do not add tech-specific advice.
- Keep it short. Bullets. No narrative. Add a diagram only if it clarifies something text cannot.
- Free-text feedback during this stage is logged the same way as the corrections in Output. See `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`.

## Output

Read `${CLAUDE_PLUGIN_ROOT}/skills/context-discovery/template.md` and use its structure.

1. Choose the directory name: ticket key, else name given by the user, else current branch name. If none applies, ask.
2. Show a concise summary in chat. Do not print the whole file. Always include: status and reason, lane and reason, key confirmed facts, assumptions, risks, open questions, missing inputs. Say the user can change the lane when approving.
3. Propose the path `.ai/dev/<name>/context-discovery.md`. If the file already exists, say it will be overwritten. Say the user can ask for the full content before approving.
4. Wait for user approval. Create no directory and do not write the discovery file before approval. Log each correction of the summary, of a recorded fact or of the lane, per `${CLAUDE_PLUGIN_ROOT}/references/feedback-log.md`. Hold the entries until the user approves or declines.
5. After approval, create the directory if needed and write the file, and the held entries to `feedback.md`.
6. If the user declines, keep the summary in chat only. Write only `.ai/dev/<name>/feedback.md`, with the decline as an entry, and say so in one line.

## Auto mode

Only when the arguments contain `--auto`. `sdlc:auto` sets it. Read `${CLAUDE_PLUGIN_ROOT}/skills/auto/policy.md` and follow its Rules and its Context discovery section. They replace the approvals of this skill. Everything else here still applies.
