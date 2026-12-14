# Implementation Summary

Structure of `implementation-summary.md`. Keep every section. Write `none` if empty. Short bullets. No code.

```md
# Implementation Summary: <feature name> (<ticket key if any>)

- Plan: `implementation-plan.md`
- Branch: `<branch>`
- Verification: `<command>`
- Status: in progress | done
- Lane: fast | full | fast -> full (<where it escalated: plan or amendment>)
- Gates: as planned | every phase | none

## Decisions
- <decision from Q&A, a blocked phase or user feedback> - <reason>

## Phases
- Phase N: <title> - done `<commit>`, <n> changed lines | in progress | not started
  - Deviation: <what differs from the plan and why>
- Review <round> / Batch N: <title> - done `<commit>` | in progress

## Follow-ups
- <out-of-scope item or unresolved question> - <where or owner>
```
