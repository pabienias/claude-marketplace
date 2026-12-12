---
name: view-model
tags: [behaviour, data-logic]
runs: 1
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write]
append_system_prompt: You are running unattended. Nobody can answer questions.
---

Create an `OfferCard` component for one offer and use it in `OfferList` instead of the plain title. The card shows the title, the discount ("20% off" for percent offers, "€5.00 off" for amount offers, formatted in the offer's currency) and an "Ends soon" badge when the offer expires within 48 hours. Expired offers must not render.
