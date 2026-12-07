# MR/PR Description

Short and simple: a reviewer reads it in a minute. Core facts only. When in doubt, leave it out. No code.

Title: the main commit subject, in the project's commit convention.

```md
## Overview
<one sentence on what was done>

## Ticket
<verified link>

## Key changes
- <area or module>: <what changed> (`path`)

## Decisions
- <decision or deviation> - <reason in a few words>

## Worth testing
- <concrete scenario>

## Notes
- <what someone must act on: breaking change, migration, config, flag, deploy order, dependent MR/PR, blocking follow-up, link the user gave>
```

Limits:
- Key changes: at most 5 bullets. One per area or module, not per file.
- Decisions: at most 3 bullets. Only when there is one.
- Worth testing: at most 5 bullets. For a change with no behaviour change, one line: no behaviour change.
- Notes: only when there is something to act on.
