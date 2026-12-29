# sdlc

Tools for the Software Development Lifecycle: planning, implementation, review and delivery.

## Install

```
/plugin marketplace add <path-or-repo-of-this-marketplace>
/plugin install sdlc@pb-claude-marketplace
```

## Contents

| Component | Type | Purpose |
|---|---|---|
| `sdlc:context-discovery` | skill | Gathers task context, sets a planning readiness status and a lane (`fast` or `full`), writes `.ai/dev/<name>/context-discovery.md` after approval. Does not plan. |
| `sdlc:plan` | skill | Reads `context-discovery.md`, honours its readiness status, runs a short Q&A, sets a gate per phase and the security review line, checks the draft in a pre-flight, writes `.ai/dev/<name>/implementation-plan.md` as a draft, shows a short summary and marks the plan approved on approval. Does not code. |
| `sdlc:implement` | skill | Reads `implementation-plan.md` (refuses a `draft` plan), or the fix batches of `implementation-review.md`, runs a readiness gate and a short Q&A, implements phase by phase with the `developer` and `verifier` agents, commits one phase at a time, after approval where the phase is gated, writes `.ai/dev/<name>/implementation-summary.md`. Does not plan or review. |
| `sdlc:amend` | skill | Adds a requirement change to the documents of a task that already has a plan. Keeps all existing text, marks the lines the change replaces `(superseded by A<n>)`, adds new phases for `implement` and lists the ticket and MR/PR follow-ups. Does not code. |
| `sdlc:review` | skill | Reads the summary, plan and discovery, reviews the finished implementation with the `requirements-reviewer` and `code-reviewer` agents, the built-in code review for bugs, the `security-reviewer` agent when the plan or the diff calls for it, and the `runtime-verifier` agent when the plan asks for `runtime` evidence, has the `refuter` agent test the bug and security findings, collects decisions per finding, writes `.ai/dev/<name>/implementation-review.md` with fix batches for `implement`. Does not change code. |
| `sdlc:submit` | skill | Drafts the MR/PR title and description from the branch diff and the sdlc artifacts, shows them for approval, then pushes the branch and creates the MR/PR. Platform agnostic. Does not change code. |
| `sdlc:auto` | skill | Runs all stages in order with `--auto` and ends on a draft MR/PR. The policy in `skills/auto/policy.md` replaces most approvals. Keeps a run log in `.ai/dev/<name>/auto-run.md` and can resume. User-invoked only. Does not merge. |
| `sdlc:agent-feedback` | skill (internal) | The rules for user feedback on an agent's tool call. Preloaded by the `developer`, `verifier`, `runtime-verifier` and reviewer agents. Not invoked by you. |
| `sdlc:codebase-context-scanner` | agent | Read-only repository scan used by `context-discovery` and `plan`. |
| `sdlc:runtime-verifier` | agent | Checks the local setup, runs the project locally and observes what the plan phases name as `runtime` evidence. Saves captures to `.ai/dev/<name>/evidence/`. Observes screens in a headless browser by default, and uses your own browser only for signed-in or cross-tab flows. Works within a time budget. When you answer one of its tool calls directly, it stops, cleans up what it started and reports a `User feedback` block before going on. Used by `review` and, for a baseline, by `implement`. Does not edit. |
| `sdlc:developer` | agent | Implements one phase: code and tests, runs the project's verification command. When you answer one of its tool calls directly, it stops and reports with status `feedback` before going on. Used by `implement`. Does not commit. |
| `sdlc:verifier` | agent | Checks one implemented phase: verification command, acceptance criteria, tests, scope. When you answer one of its tool calls directly, it stops and reports with verdict `feedback` before going on. Used by `implement`. Does not edit. |
| `sdlc:requirements-reviewer` | agent | Checks the finished implementation against ticket, discovery, plan criteria, recorded decisions and an optional reference implementation. When you answer one of its tool calls directly, it stops and reports a `User feedback` block before going on. Used by `review`. Does not edit. |
| `sdlc:code-reviewer` | agent | Runs the verification command, reviews the diff against the project's conventions first, marks fixes that conflict with them as `incompatible` and recorded decisions that conflict with them as `decided`. When you answer one of its tool calls directly, it stops and reports a `User feedback` block before going on. Used by `review`. Does not edit. |
| `sdlc:security-reviewer` | agent | Calls the built-in security review on the branch and returns its findings. When you answer one of its tool calls directly, it stops and reports a `User feedback` block before going on. Used by `review`. Does not edit. |
| `sdlc:refuter` | agent | Tries to disprove each correctness and security finding from the code. Returns `confirmed`, `refuted` or `unproven` with evidence. Used by `review`. Does not edit. |
| `references/security-triggers.md` | reference | The kinds of change that call for a security review. Read by `plan` and `review`. |
| `references/feedback-log.md` | reference | What counts as feedback, who logs it, how a skill handles an agent's feedback report and the entry format of `feedback.md`. Read by the stage skills, and after the reminder of the hook. |
| `hooks/feedback-reminder.sh` | hook (`UserPromptSubmit`) | On a task branch, reminds the agent to log a prompt that corrects sdlc work. Registered in `hooks/hooks.json`. Read-only. Never blocks a prompt. |

## Permissions

Skills pre-approve read-only tools only. File writes, branch changes and commits follow your own permission settings and prompt as usual. Subagents inherit those settings. To reduce prompts in `plan`, `amend`, `implement` and `review`, allow `Edit(.ai/dev/**)` (covers writing new files too) for plan, summary, review and `feedback.md` files, and `Bash(git add:*)` and `Bash(git commit:*)` for the per-phase commit. `submit` prompts for the push and the MR/PR creation. An ungated phase commits without a question from the skill; your permission settings still apply to the commit itself. `review` pre-approves the `Skill` tool to call the built-in code review and security review.

For an unattended `sdlc:auto` run, also allow the push and the MR/PR creation command of your platform. The `runtime-verifier` runs the project's own start commands; allow those per project.

## Flow

Manual: `context-discovery` → `plan` → `implement` → `review` → `implement` (fix batches) → `review` … until the review status is `approved` → `submit`.

Requirement change after planning: `amend` → `implement` → `review` → `submit`.

Lane: `context-discovery` sets `fast` for a small, well-understood task in one module with no core change, and `full` otherwise. Force it with `--fast` or `--full`. In the `fast` lane the plan has at most 2 phases and no Q&A, and no phase is gated. A plan that outgrows it becomes `full`.

Gates: the plan marks a phase `Gate: yes` when it touches a core change, changes a screen, or rests on an assumption taken automatically. `implement` asks for approval before the commit of a gated phase only. At setup you can gate every phase or none.

Security review: `plan` checks the scope against `references/security-triggers.md`, asks on a match and records the answer in the plan. `review` runs the security track on `yes`. On `no` it checks the diff against the same list and asks once on a match.

Review tracks: requirements, code quality and correctness always run. Correctness is the built-in code review, at `low` effort in the `fast` lane, `medium` in the `full` lane and `high` when the plan has core changes. A diff over 400 changed lines is reviewed in runs of consecutive phase commits. The `refuter` tests every correctness and security finding: `confirmed` is recommended for a fix, `unproven` is yours to decide, `refuted` is listed as dropped. The built-in security review always compares the branch with the repository's default branch. A `REVIEW.md` at the repository root is passed to the `code-reviewer` as a guideline. In the `fast` lane the review asks one question for all decisions and runs one round.

Auto: `sdlc:auto <task>` runs the same stages. You answer the discovery questions. After that it asks only what `skills/auto/policy.md` lists as an escalation, for example a plan with core changes or a finding that conflicts with a project convention. It stops on a draft MR/PR with the state `Ready`, `Waiting` or `Blocked`.

## Evidence

Each plan phase states its evidence: `checks` (verification command and tests) or `runtime: <what to observe>`. For `runtime`, `review` runs the `runtime-verifier`, unless earlier evidence already covers the reviewed code. The agent may write one capture script outside the working tree to drive a headless browser that is already installed. It never installs tools. The review and the MR/PR description state the level reached: `checks only`, `runtime`, `runtime with captures` or `not available: <reason>`. A missing local setup gives `not available`, not a failed review.

## Feedback

When you reject or correct something a stage produced, or stop at an approval, the running skill appends one entry with your exact words to `.ai/dev/<name>/feedback.md`. Plain approvals and new requirements are not logged. Logging adds no question and does not change the flow. The log never goes into the MR/PR description. The rules are in `references/feedback-log.md`. What an agent does when you answer its tool call is in `skills/agent-feedback/SKILL.md`.

A correction typed after a stage finished, or in a new session, is covered by a hook. It fires on each prompt you submit while any `implementation-plan.md` or `implementation-summary.md` under `.ai/dev/`, at any depth, mentions the current branch. It looks in the directory the session started in, then at the repository root. It never fires on `main` or `master`. It adds one line of context per typed prompt, which names the `.ai/dev/` directory where the branch was found, and the agent decides whether the prompt is feedback and picks the task directory.

A single plugin hook cannot be turned off while the plugin stays enabled. Either disable the plugin, or set `disableAllHooks` in your settings, which turns off every hook.

## Evals

Cases in `evals/`: `correction`, `correction-no-keywords`, `not-feedback`, `no-task`. Each builds a small fixture repo with `scaffold.sh`. Run from the marketplace root:

```
claude plugin eval ./plugins/sdlc --model sonnet --scaffold --allow-tools Edit Write --no-publish --max-cost-usd 3 -j 2
```

`--allow-tools Edit Write` is needed because the agent writes `feedback.md` and changes the fixture code. Runs with and without the plugin by default. Results go to `evals/results/` (gitignored).

The suite covers only feedback typed outside a stage. A case is a single prompt, so the captures at approval points and on tool-call answers are not covered.

## Models

| Agent | Model |
|---|---|
| `codebase-context-scanner` | `haiku` |
| `developer` | `sonnet`. A new `opus` developer takes over in the second fix round of a phase. |
| `verifier` | `sonnet` |
| `requirements-reviewer`, `code-reviewer` | `sonnet`. `opus` in auto mode. |
| `runtime-verifier` | `sonnet` |
| `security-reviewer`, `refuter` | `sonnet` |
| Correctness track | The built-in code review, on the session model. |
