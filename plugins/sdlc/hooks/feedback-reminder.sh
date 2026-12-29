#!/bin/sh
# UserPromptSubmit hook: prints one reminder line when the current branch belongs to an sdlc task.
# Read-only. Every path exits 0, so it never blocks a prompt.

root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
ref=$(git symbolic-ref --quiet HEAD 2>/dev/null) || exit 0
branch=${ref#refs/heads/}
case $branch in
  '' | main | master) exit 0 ;;
esac

plugin_root=${CLAUDE_PLUGIN_ROOT:-}
if [ -z "$plugin_root" ]; then
  case $0 in
    */*) script_dir=${0%/*} ;;
    *) script_dir=. ;;
  esac
  plugin_root=$(CDPATH= cd -- "$script_dir/.." 2>/dev/null && pwd) || exit 0
fi

# The directory the session started in. It is skipped when it is outside the current
# work tree, e.g. after Claude moved to another worktree.
session=$(CDPATH= cd -- "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null && pwd -P)
case $session/ in
  "$root"/*) ;;
  *) session=$root ;;
esac

for base in "$session" "$root"; do
  # git grep, because not every grep can limit a recursive search to file names.
  git -C "$base/.ai/dev" grep --no-index -qF -e "$branch" -- '*implementation-plan.md' '*implementation-summary.md' 2>/dev/null || continue
  printf '%s\n' "sdlc: if this prompt rejects, corrects or asks to redo sdlc work of the current task, append an entry to that task's feedback.md under ${base}/.ai/dev/ as ${plugin_root}/references/feedback-log.md says; otherwise ignore this line and do not mention it."
  exit 0
done

exit 0
