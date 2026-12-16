# Platforms

Find the platform from `git remote get-url origin`. Use the matching command line tool. Check that it is installed and signed in before anything else. Another platform, or no tool: work from what the user pastes, report only.

`<n>` is the MR/PR number. Run the commands from the repository.

## GitHub (`gh`)

| Step | Command |
|---|---|
| Signed in | `gh auth status` |
| MR data, CI | `gh pr view <n> --json title,body,author,url,baseRefName,headRefName,headRefOid,statusCheckRollup` |
| Line threads | `gh api repos/{owner}/{repo}/pulls/<n>/comments --paginate` |
| General comments, reviews | `gh pr view <n> --json comments,reviews` |
| Fetch code | `git fetch origin pull/<n>/head <target>`, then use the head commit id |

Post: one pending review holds every comment.

- Write the payload to a temporary file outside the repository:
  `{"commit_id": "<head>", "body": "<general comments>", "comments": [{"path": "<path>", "line": <line>, "side": "RIGHT", "body": "<comment>"}]}`
- Leave out `event`. That keeps the review pending.
- `gh api repos/{owner}/{repo}/pulls/<n>/reviews --input <file>`
- The user publishes it on the PR page with "Submit review".
- A pending review of the user already exists: stop and say so.

## GitLab (`glab`)

| Step | Command |
|---|---|
| Signed in | `glab auth status` |
| MR data, CI, diff commits | `glab api projects/:id/merge_requests/<n>` (`diff_refs`, `head_pipeline`) |
| Threads | `glab api projects/:id/merge_requests/<n>/discussions --paginate` |
| Fetch code | `git fetch origin merge-requests/<n>/head <target>`, then use the head commit id |

Post: one draft note per comment.

- General: `glab api --method POST projects/:id/merge_requests/<n>/draft_notes -f note="<comment>"`
- On a line, add: `-f "position[position_type]=text" -f "position[base_sha]=<base_sha>" -f "position[start_sha]=<start_sha>" -f "position[head_sha]=<head_sha>" -f "position[old_path]=<path>" -f "position[new_path]=<path>" -f "position[new_line]=<line>"`. The three commit ids come from `diff_refs`.
- The user publishes the drafts on the MR page with "Submit review".

## Both

- The fetch by MR/PR reference fails, for example on a merged one: `git fetch origin <head commit id> <target>`.
- Never publish, approve, resolve a thread or change the MR.
- A post fails: keep the comment in the report as not posted, with the error. Do not retry in another way.
