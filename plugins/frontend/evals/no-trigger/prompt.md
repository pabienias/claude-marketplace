---
name: no-trigger
tags: [trigger]
runs: 1
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
append_system_prompt: You are running unattended. Nobody can answer questions.
---

In `src/components/SaveBar.tsx`, change the Save button label to "Save changes" and give the Cancel button the `btn-secondary` class instead of `btn-primary`.
