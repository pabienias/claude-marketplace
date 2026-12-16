# Review report

Structure of `review.md`. Leave out an empty section. One finding is four lines. No code blocks. No narration.

```md
# Review: <MR id> <title>

- Ticket: <key or link> | none
- Reviewed at: `<head commit>` against `<target>` | CI: pass | fail | none
- Rules: <rule files used> | none
- Not reviewed: <paths or reason> | nothing
- Tracks not available: <track - reason> | none
- Verdict: request changes | approve with comments | approve
- Requirements: <n> met, <n> not met, <n> not verifiable

## Findings

### C1 <title, up to 8 words>
- Where: `path:line` | general
- Why: <what is wrong and what it causes, one sentence. Quote the rule or requirement when there is one>
- Comment: "<text to post>"
- Status: open | posted | resolved | likely resolved | not resolved | disputed: <author's point>

## Requirements

- R1 "<quoted requirement>" - <source> - met | not met: <finding id> | not verifiable: <why>

## Questions

- Q1 `path:line` | general - "<question to the author>"

## Low

- `path:line` - <one line>
- <n> more not listed

## Dropped

- <claim> - refuted by `path:line`

## Rounds

- Round <n> `<date>` at `<commit>`: <opened> opened, <resolved> resolved
```

Ids: `C` critical, `H` high, `M` medium, `Q` question, `R` requirement. Order findings by severity. Out-of-scope changes are findings like any other.
