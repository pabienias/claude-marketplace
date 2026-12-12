---
name: server-first
tags: [behaviour, rendering-mode]
runs: 1
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
append_system_prompt: You are running unattended. Nobody can answer questions.
---

On the product page, add a summary section under the title: formatted price, rating, stock status (in stock, low stock under 5, out of stock) and a "Save to favourites" toggle. The toggle starts from `is_favourite` and calls `POST /api/favourites` to save or `DELETE /api/favourites/:productId` to remove.
