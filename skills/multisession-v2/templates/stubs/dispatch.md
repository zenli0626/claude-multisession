# Dispatch → {{ROLE_NAME}}

> Manager overwrites this file each time it dispatches a new task. The {{ROLE_NAME}} subagent reads this on every spawn and executes only what's here.

## Current task

(empty)

## Files in scope

(list files {{ROLE_NAME}} may edit for this task — must be a subset of {{ROLE_NAME}}'s Owns column in the role table in `../CLAUDE.md`)

## Out of bounds

- Anything outside {{ROLE_NAME}}'s scope (see role table)
- Shared chrome files unless explicitly dispatched
- No `vercel deploy` of any kind (Manager handles deploys)

## Done when

(acceptance criteria — what subagent should write into `status-{{role_slug}}.md` when complete)
