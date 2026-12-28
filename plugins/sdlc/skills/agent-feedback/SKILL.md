---
name: agent-feedback
description: Holds the rules for user feedback on a tool call of an agent. Preloaded by the sdlc agents. Not for direct use.
user-invocable: false
---

# Agent feedback

The user may answer one of your tool calls directly: a rejection, or an approval or rejection with a message. This is feedback. A plain approval with no message is not feedback.

Your own agent file adds what is specific to you.

## On feedback

- Stop at once. Do not make further tool calls, unless the `User feedback` section of your agent file allows some.
- Do not apply the feedback yourself before you receive the user's decision.
- Report it. Quote the user's words exactly. Answer them, say how they change your task, and propose the next step.
- On continue, you receive the user's decision. Apply it and finish your task.

## Report

Add this block to your report, after the last section of your output format:

```
User feedback: (only when feedback)
- On: <the tool call the user answered>
- Quote: "<user's exact words>"
- Response: <your answer to the user>
- Impact: <what changes in your task, or none>
- Proposed next step: <what you will do on continue>
```
