#!/bin/sh
# UserPromptSubmit hook: prints one reminder line when the current branch belongs to an sdlc task.
# Read-only. Every path exits 0, so it never blocks a prompt.

# Byte order, so "first in sorted order" does not depend on the locale.
LC_ALL=C
export LC_ALL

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

for dir in "$root"/.ai/dev/*/; do
  for file in "${dir}implementation-plan.md" "${dir}implementation-summary.md"; do
    [ -f "$file" ] || continue
    # The backticks keep feat/x from matching a file that only names feat/x-2.
    grep -qF -e "\`$branch\`" "$file" 2>/dev/null || continue
    task=${dir#"$root"/}
    printf '%s\n' "sdlc: if this prompt rejects, corrects or asks to redo sdlc work of this task, append an entry to ${task}feedback.md as ${plugin_root}/references/feedback-log.md says; otherwise ignore this line and do not mention it."
    exit 0
  done
done

exit 0
