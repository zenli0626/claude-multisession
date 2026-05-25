{{PROD_GUARDRAIL}}

> ## 🧑‍✈️ Manager + Subagents mode
>
> **Master goal:** {{MASTER_GOAL}}
>
> **One Claude session.** This tab is **Manager**. Manager spawns workers as background subagents via the Agent tool — no separate tabs, no human-relay between sessions. The harness auto-notifies Manager when each subagent completes.
>
> ### Roles
>
> {{ROLE_TABLE}}
>
> ### Spawning a subagent
>
> Manager's pattern for any non-trivial executor work:
>
> 1. **Write the task** to `.multisession/dispatch-{role}.md` (overwrite — current state, not history).
> 2. **Spawn the subagent** with `run_in_background: true` so Manager can keep working in parallel:
>    ```
>    Agent(
>      description="<short 3-5 word task description>",
>      subagent_type="<see role table>",
>      prompt="You are <role> per CLAUDE.md's 🧑‍✈️ section. Read .multisession/dispatch-<role>.md and execute. Only edit files in your role's scope per the role table. Write status to .multisession/status-<role>.md when done. Never run `vercel deploy` (Manager handles deploys).",
>      run_in_background=true
>    )
>    ```
> 3. **Continue with other work** while the subagent runs (other subagents, preview deploys, reading code, etc.). The harness will notify when the background subagent completes.
> 4. **On notification:** read `.multisession/status-{role}.md` (and the Agent's return summary if useful), triage findings, dispatch follow-ups or move forward.
>
> {{SPAWN_EXAMPLES}}
>
> ### Parallel spawn
>
> If two roles have independent work, call BOTH Agents in the **same message** (multiple tool calls in one block). They run in parallel and notify Manager independently.
>
> ### Hard rules
>
> - **Manager never edits code.** This is the discipline that keeps the model coherent. All code edits go through a subagent dispatch. Manager writes dispatches, reads status, runs deploys, and orchestrates.
> - **Workers never deploy.** Only Manager runs `vercel deploy` (preview is fine; production deploy requires the owner's literal ship phrase per the production guardrail above).
> - **QA never edits code or proposes fixes.** QA enumerates journeys (PM mode), executes against preview (QA mode), and files findings. Manager triages back to ICs.
> - **Subagent prompts must explicitly state the role's scope** so workers don't drift into other roles' files. Reference the role table by row.
> - **Write status files even though Agent returns a summary.** Future sessions read `.multisession/status-*.md` directly; the Agent return summary is ephemeral.
> - **Re-read `.multisession/` files at the start of every Manager turn.** They change as subagents complete.
>
> ### When to NOT spawn a subagent
>
> - Read-only file inspection Manager can do directly via Read / Bash grep. Don't spawn for what's a 3-second tool call.
> - Single-line edits where the dispatch overhead is bigger than the edit. (Rare — but if it's truly trivial, just describe what you'd do and ask the owner to paste it themselves.)
> - Architectural decisions or scope questions. Manager surfaces those to the owner, doesn't delegate.

> ## 🗂 `.multisession/` directory
>
> Coordination state. Manager owns. Each file holds **current state, not history** (except `manager-log.md` and `qa-journeys.md` which are append-only).
>
> - `manager-log.md` — Manager's running log of decisions, dispatches, integration notes. **Append-only.**
> - `dispatch-{role}.md` — Current task brief for each role. Manager overwrites per dispatch.
> - `status-{role}.md` — Latest status report. Subagent overwrites per completion.
> - `qa-journeys.md` (if QA role exists) — Append-only catalog of every user journey worth testing. Built up by QA in PM-mode, reused across QA-mode cycles.
> - `README.md` — index of what each file does (don't edit unless adding new roles).
