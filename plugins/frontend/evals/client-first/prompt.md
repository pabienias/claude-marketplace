---
name: client-first
tags: [behaviour, rendering-mode]
runs: 1
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
append_system_prompt: You are running unattended. Nobody can answer questions.
---

Add a Users page at `/users`. It lists users from `GET /api/users` (fields: `id`, `name`, `email`, `status`: `active` | `invited` | `disabled`). Add a search input that matches name or email, and a status filter.
