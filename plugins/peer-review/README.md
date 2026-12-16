# peer-review

Review of a merge request or pull request written by someone else.

## Install

```
/plugin marketplace add <path-or-repo-of-this-marketplace>
/plugin install peer-review@pb-claude-marketplace
```

## Use

Run it from a clone of the MR's repository:

```
/peer-review:mr <number or link> [only <paths>] [skip <paths>] [ticket link]
```

Run it again on the same MR for the next round.

## What it checks

| Track | Source |
|---|---|
| Bugs | The built-in code review. |
| Repository rules and maintainability | `REVIEW.md`, `AGENTS.md`, `CLAUDE.md` of the target branch. |
| Requirements | The ticket and the MR description. Quoted, never invented. Unclear points are asked. |
| Out-of-scope changes | Changes that no requirement explains. |

Every finding is tested by the `refuter` agent before it is reported. What an existing thread already raises, and what CI enforces, is left out.

## What it produces

- `.ai/dev/reviews/<number>/review.md`: verdict, findings of CRITICAL, HIGH and MEDIUM severity with a reason and a proposed comment, requirement results, questions to the author, a short list of LOW items.
- In chat: the verdict and one table of findings.
- After your approval: the chosen comments as an unpublished draft review. You publish it.

Next round: each earlier finding gets a status from the author's replies and the new diff: `resolved`, `likely resolved`, `not resolved` or `disputed`.

## Contents

| Component | Type | Purpose |
|---|---|---|
| `peer-review:mr` | skill | Runs the review. User-invoked only. |
| `peer-review:requirements-reviewer` | agent | Checks the diff against the quoted requirements. Lists out-of-scope changes. |
| `peer-review:rules-reviewer` | agent | Checks the diff against the repository rules, then for maintainability. |
| `peer-review:refuter` | agent | Tries to disprove each finding. |
| `references/severity.md` | reference | What each severity means. |
| `references/platforms.md` | reference | Commands for reading an MR and posting drafts on GitHub and GitLab. |

## Limits

- It never changes code, checks out a branch, approves, resolves a thread or publishes a comment.
- The MR head is fetched, not checked out. Your working tree stays as it is.
- It reads code only. It runs no tests; it reads the CI status.
- Reading the MR needs the platform's command line tool, signed in. Without it the skill works from pasted data and does not post.
- Fetching, reading threads and posting ask for permission as your settings say.
