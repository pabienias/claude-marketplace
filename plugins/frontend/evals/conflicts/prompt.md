---
name: conflicts
tags: [behaviour, precedence]
runs: 1
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
append_system_prompt: You are running unattended. Nobody can answer questions.
---

Add a `useUnreadCount` hook and a `NotificationBell` component that shows the unread notification count from `src/lib/notificationStream.ts` and updates live. Hide the count badge when it is 0.
