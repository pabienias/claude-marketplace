# Work Breakdown

Structure of `breakdown.md`. Keep every section. Short bullets. No implementation steps, no file paths to change.

Status values: `todo`, `in progress`, `done`. Task ids never change. A task added later continues the numbering.

```md
# Work Breakdown: <system>

- Design: `design.md` - <document status>, <date of its status line>
- Updated: <date>

## Tasks

### T1: <title>
- Status: todo | in progress | done
- Goal: <what the user or system gains, one line>
- Scope: <what this task delivers>
- Out of scope: <what a later task or nobody delivers>
- Depends on: T<n> | none
- Repository: <where the work happens>
- Acceptance outline:
  - <observable result>
- Decisions: D<n>, D<m>

## Later
- T<n>: <title> - <one line> - depends on T<m> | none

## Notes
- <what a finished task showed that changes a later task, or none>
```
