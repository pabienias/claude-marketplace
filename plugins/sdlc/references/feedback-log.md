# Feedback log

`feedback.md` in the task directory records what the user rejected or corrected in sdlc work. Read by every stage skill.

## What counts

- Feedback: a rejection, a change request, or a correction of something a stage produced.
- A stop at an approval is feedback.
- Not feedback: a plain approval, or a new requirement (that is `sdlc:amend`).
- Picking an offered option is not feedback, unless it rejects, asks for changes or overrules a recommendation.
- Judge by meaning, not by keywords. Any language.

## Who writes and when

- Only the running skill writes. An agent reports `feedback` and the calling skill writes the entry. The exception is `Outside a stage`.
- One entry per rejection or correction.
- Append it once you have acted on the feedback, before your next question or the end of the turn.
- While no task directory exists, keep the entries in memory and write them with the first file.

## An agent's feedback report

For the running skill. A report with a `User feedback` block means the user answered one of the agent's tool calls directly.

- Handle it as feedback first, whatever its other lines say, such as `fail` or `not available`.
- Show the `User feedback` block as it is.
- Ask the user: proceed as proposed, adjust, or stop.
- Never answer for the user, and never overrule the feedback from the plan.
- Continue the same agent with the decision.
- Log it, with `Trigger: tool-call feedback` and that agent as `Target`.

## Outside a stage

- A prompt that corrects sdlc work while no stage skill runs: you write the entry, with `Trigger: free-text, outside stage`.
- No task directory named: it is the one under `.ai/dev/` whose plan or summary names the whole current branch, not a longer name or a word that contains it. When none does, write no entry. When several do, take the one whose summary has exactly this branch on its `Branch:` line, else the most recently changed of them. Do not ask the user.
- `Stage` and `Target` name the stage whose output is corrected.
- If you change code for it outside `sdlc:implement`, say so in `Resolution`.

## Entry format

```md
## F<n>
- Date: <date>
- Stage: <stage> / <phase, batch or step>
- Target: <skill, agent or artifact the feedback is about>
- Trigger: request changes | reject | stop | tool-call feedback | overrule | missed finding | free-text | free-text, outside stage
- Rejected: <one line: what was proposed or done>
- Quote: "<user's exact words>"
- Resolution: <what was done instead, or open>
```

- `Stage`: the skill name without `sdlc:`.
- `Target`: a name and its kind, such as `plan skill` or `developer agent`, or a file name.
- `Quote`: the user's words. When they only picked an option, its label.

## Rules

- Append only. Never edit or delete an entry. Ids never change. A new entry takes the next number.
- Record, do not judge. No cause, no proposal.
- Logging never adds a question and never changes what you do next.
