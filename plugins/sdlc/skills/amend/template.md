# Amendment formats

What `sdlc:amend` adds to each document. `<n>`: the amendment number. `<date>`: today, `YYYY-MM-DD`. Create a section at the end of the file the first time it is needed.

## Every document

- Entry: `A<n> (<date>): <change> - <source>`
- Replaced line: `<existing line, unchanged> (superseded by A<n>)`

## context-discovery.md

```md
## Amendments
- A<n> (<date>): <change> - <source> [r]
```

Add `[r]` to References, numbered after the last one, in the format of the discovery template.

## implementation-plan.md

```md
## Amendments
- A<n> (<date>): <change> - <source>
  - Scope: <added or removed scope, or none>
  - Decisions: <Q&A answers, or none>
  - Core changes: <or none>
  - Assumptions: <or none>
  - Risks: <or none>
  - Lane: unchanged | fast -> full
  - Security review: unchanged | yes - <trigger>
  - Branch: `<the task branch, or a new one when it is merged>`
```

New phases go after the last phase, in the phase format of the plan template, with the id in the title: `### Phase N: <title> (A<n>)`.

## implementation-summary.md

- Decisions: `- A<n> (<date>): <change> - <source>`
- Phases: `- Phase N: <title> (A<n>) - not started`, one line per new phase
- Follow-ups:
  - `- Ticket: <parts that contradict A<n>> - user`
  - `- MR/PR description: update with sdlc:submit, if one is open - user`
  - `- <replacement for a superseded follow-up> - <owner>`
