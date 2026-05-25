<!--
  multisession protocol block — appended into a project's CLAUDE.md by
  `/multisession init`. Placeholders ({{...}}) are substituted by the skill.
  If the project is NOT a Vercel deploy target, the {{PROD_GUARDRAIL}}
  block is removed entirely before injection.
-->

{{PROD_GUARDRAIL}}

> ## 🧭 Parallel-session file scope (read this on session start)
>
> **Master goal:** {{MASTER_GOAL}}
>
> Multiple Claude sessions may be editing this repo at the same time (the owner runs parallel terminal-tab sessions, each working on a different feature toward the master goal). To avoid stomping on each other's edits, **declare your scope at session start** and respect the table below.
>
{{SCOPE_TABLE}}
>
> **Coordination rules:**
> 1. **Re-Read before Edit** for any file in the "Shared chrome" row — another session may have touched it since you last read.
> 2. **Don't deploy.** Preview deploys (`vercel deploy --yes`) and local dev (`vercel dev`) are fine. Production deploys are the owner's call only.
> 3. **Separate test-data namespaces.** Use a scope-specific prefix for any seeded data (e.g. `test-admin-*` vs `test-customer-*`) so database unique constraints don't collide.
> 4. **Announce in your first response** which scope you're in. Use the template under "Opening a new Claude session" below.
> 5. **If a task crosses scope**, stop and ask the owner first. Don't reach for a "small fix" in another session's territory — that's how merge nightmares start.

> ## 🚀 Opening a new Claude session (read this if you're a new session)
>
> 1. **`cd` to this project root** if you aren't already.
> 2. **Read this entire `CLAUDE.md`** plus any `NEXT-STEPS.md` / backlog file in the root.
> 3. **Confirm your scope in your first reply to the owner.** Template:
>
>    > "I'm working in the **[scope-name]** scope. I'll edit: `<file list from the Owns column>`. I'll hand off: `<file list from the Hands off column>`. I won't run production deploys. Ready for the task."
>
> 4. Then wait for the owner's actual task instruction. Don't guess.
>
> If the owner didn't tell you a scope, ask which one before doing anything. Run `/multisession claim` if available.
