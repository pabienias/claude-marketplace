---
name: breakdown
description: Turns an approved system design into an ordered list of development tasks in .ai/design/<system>/breakdown.md - the first 2 or 3 tasks in full, the rest as one line each. `next` details the following tasks after the earlier ones are done. Fifth phase of system-design:design.
when_to_use: Use when the user wants to split an approved system design into tasks, plan the order of the work, or detail the next tasks of an existing breakdown. Needs design.md with status approved or approved with accepted risks. Not for changing the design, and not for implementation planning of a single task.
argument-hint: "[system name] [next]"
allowed-tools: Read, Glob, Grep, AskUserQuestion
---

# Breakdown

Split an approved design into tasks, each small enough for one development cycle. Output is `breakdown.md`. Each task is later handed, one at a time, to the development process.

You MUST NOT change the design, write implementation steps, or name files to change.

## Inputs

Arguments: $ARGUMENTS

- Directory: `.ai/design/<slug>/`. Called by `system-design:design`: the message gives system and directory.
- `design.md`: document status `approved` or `approved with accepted risks`. Else stop and name the skill to run first: the owning phase skill for a section that is not approved, `system-design:review <slug>` for status `designed` or `changes requested`.
- `decisions.md`, `open-questions.md`.
- `${CLAUDE_PLUGIN_ROOT}/skills/breakdown/template.md`.
- Mode from the arguments: none is Run, `next` is Next. `breakdown.md` present and mode Run: say so and offer `next` or redo.

## Run

1. **Split.** List the tasks that deliver every `now` feature and core operation of the design. A task:
   - fits one development cycle and one repository,
   - leaves the system working when it is done,
   - states intent and constraints only.
2. **Order.** By dependency. The first task:
   - New product (charter `Existing system: none`): the thinnest end-to-end path through one core operation.
   - Extension: the task that tests the riskiest assumption of the design.
3. **Detail.** Write the first 2 or 3 tasks in full, as the template says. Every other task is a title and one line under Later. Name the decision ids that constrain each full task.
4. **Check.** Every `now` feature and core operation maps to a task. No task delivers something the design defers. Every `Depends on` exists and the order respects it. An open question that blocks a full task is named in it.
5. **Approve.** Show the file content. Wait. Apply changes and show again. Write `breakdown.md` after approval.
6. **Summary.** At most 5 bullets: task count, the first task and why it is first, tasks in full, path. End with how to start a task: give the task entry and the path to `design.md` to the context discovery step of the development process.

## Next

1. Read `breakdown.md`. Ask with `AskUserQuestion` for the status of every task not `done`, when the user did not give it.
2. Ask what the finished tasks showed that the design or the later tasks did not expect. Record it under Notes.
3. A note that contradicts the design: stop. Say to run the owning phase skill in revise mode, then this skill again with `next`.
4. Detail the next 2 or 3 tasks from Later in full. Reorder or add tasks when the notes require it. Ids never change.
5. Show what changed. Wait for approval. Write.

## Rules

- A design error found during a task is fixed in the design first: `revise` in the owning skill, with a decision entry. Then `next`.
- Tasks state what and why. How belongs to the development process.
- Detail only 2 or 3 tasks ahead. Later tasks stay one line until the earlier ones are done.
- Every question goes through `AskUserQuestion`.
- Write only `breakdown.md`. Never edit other files.
- Short messages. The document holds the detail.
