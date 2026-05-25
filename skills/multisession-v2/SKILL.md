---
name: multisession-v2
description: Bootstrap a project for the single-tab Manager+Subagents pattern — one Claude session orchestrates IC-A / IC-B / QA workers as background subagents via the Agent tool, with auto-notification on completion (no manual tab-relay). Use this for most projects. Sister skill `multisession` (v1) is for the rarer case of genuinely multi-day parallel sessions across separate tabs.
usage: /multisession-v2 [init | migrate-from-v1]
---

# multisession-v2

The cleaner successor to the multi-tab `multisession` skill. Same coordination discipline (dispatch/status files + scope ownership), but one Claude session handles everything — Manager spawns workers as **background subagents** via the Agent tool, and the harness auto-notifies Manager when each completes.

## Why a v2

The original `multisession` skill (multi-tab) was built before Claude Code's subagent tooling matured. Today, the Agent tool with `run_in_background: true` gives the parallelism (multiple subagents fire in one message, run independently, notify on completion) AND the context isolation (each subagent has its own window) — *without* the human relay friction of "copy this line, paste into that tab, wait, paste status back."

In real use this held up: the 3-tab Manager+IC+QA pattern worked, but the human-as-messenger overhead was the bottleneck. v2 fixes it.

## When to invoke

- **Default for most multi-role projects.** Suggest this skill over v1 unless the project specifically needs long-lived parallel sessions (multi-day, different model tiers per role, or pair-driving with a human collaborator who owns a tab).
- When the user says "I want Manager+IC+QA for this project."
- When migrating an existing v1-pattern project that's tired of the relay overhead.

## When NOT to invoke

- Single-role projects. Plain `Agent(...)` calls without scaffolding work fine.
- Projects that already have a v1 multisession protocol AND the user explicitly wants to keep using multi-tab. Don't migrate without ask.

---

## Subcommands

### `/multisession-v2 init`

Default action. Adds the **Manager+Subagents** protocol to the current project's `CLAUDE.md` and scaffolds `.multisession/` for dispatch/status files.

**Pre-flight checks (do in parallel):**
1. `pwd` — what's the working directory?
2. Is there a `CLAUDE.md`? (`ls CLAUDE.md`) If yes, read it — append/merge, don't overwrite.
3. Is this a Vercel project? (`ls .vercel/project.json` — add prod-deploy guardrail if yes)
4. Is the working dir the real project root or a parent container? (heuristic: package.json / .git / index.html present?)
5. Does the project already have a v1 multisession protocol? (grep `CLAUDE.md` for `🧭 Parallel-session file scope` or `🧑‍✈️ Manager + IC mode`) If yes, tell the user and offer `/multisession-v2 migrate-from-v1` instead of init.

**Then ask (one question at a time via `AskUserQuestion`):**

a. **Master goal in one sentence.**

b. **Roles needed.** Default to `Manager + IC + QA` (most projects). Variants:
   - `Manager + IC-A + IC-B + QA` (two separate IC scopes, e.g. admin vs customer-portal)
   - `Manager + IC + QA + Security` (when there's a third reviewer role)
   - `Manager + IC` (no QA — early-stage prototypes only)
   - Let the user pick or pass a custom list.

c. **For each non-Manager role: what files/dirs does it own?** Either prompt explicitly or propose from subdirectory listing.

d. **Production guardrail (if Vercel project).** Confirm production URL + literal ship phrase (default `"ship to prod"`).

**Build the protocol section:**
- Read `templates/protocol.md` (the v2 main scaffold).
- For `{{ROLE_TABLE}}`: build a markdown table from the user's role + ownership answers. Include columns: Role | Spawned as | Owns (edit) | Returns to Manager via.
- For `{{SPAWN_EXAMPLES}}`: render concrete Agent-tool spawn examples for each non-Manager role using `templates/spawn-example.md` as a fragment template.
- For `{{PROD_GUARDRAIL}}`: same logic as v1 — read `templates/prod-guardrail.md`, substitute `{{PROD_URL}}` and `{{SHIP_PHRASE}}`, inline. If no Vercel project, drop the block.
- For `{{MASTER_GOAL}}`: the one-sentence answer.

**Scaffold `.multisession/`:**
- Create `.multisession/` directory.
- Write `.multisession/README.md` describing what each file is (one paragraph from `templates/multisession-readme.md`).
- Write empty stub files: `manager-log.md`, `dispatch-{role}.md` and `status-{role}.md` for each non-Manager role, plus `qa-journeys.md` if QA is one of the roles.
- Each stub uses the template fragments in `templates/stubs/` so they have the expected sections (Last update / Files changed / Blocked / Next).

**Inject into CLAUDE.md:**
- Append protocol section near the top, under any "Project context" paragraph.
- If no CLAUDE.md, create one with `Project: {{MASTER_GOAL}}` header + the protocol.

**Confirm to the user:** echo the diff, list the scaffolded files with absolute paths, remind them the next-session opening line is just `Read CLAUDE.md and act as Manager` (no separate IC-A / IC-B tabs to open).

---

### `/multisession-v2 migrate-from-v1`

Use when a project has the v1 (multi-tab) protocol and the user wants to switch to single-tab subagents without losing the `.multisession/` history.

**Steps:**
1. Confirm with the user that they want to migrate (this is a one-way doc change; v1 multi-tab instructions get removed).
2. Read `CLAUDE.md`. Find the v1 protocol block — typically headed `🧭 Parallel-session file scope` or `🧑‍✈️ Manager + IC mode` (Vercel guardrail at top stays).
3. Extract the existing role + scope table (preserve the user's scope ownership).
4. Replace the v1 protocol block with the v2 protocol (using templates/protocol.md + the extracted role table). Don't touch the existing `.multisession/` files — they're compatible.
5. Update any `SETUP.md` in `.multisession/` to the v2 version (no "open Tab 2 with this prompt" instructions; instead "Manager spawns subagents via Agent tool").
6. Echo the diff and the new opening line.

---

## What the v2 protocol looks like (the injected scaffold)

The thing the skill writes into the project's CLAUDE.md, roughly:

```markdown
> ## 🧑‍✈️ Manager + Subagents mode
>
> **One Claude session.** Manager spawns workers (IC-A, IC-B, QA, …) as background subagents via the Agent tool. The harness auto-notifies Manager when each subagent completes — no human-as-messenger.
>
> | Role | Spawned as | Owns (edit) | Returns via |
> |---|---|---|---|
> | Manager (this session) | — | dispatches + manager-log.md + deploys | — |
> | IC-A | Agent(subagent_type="general-purpose", run_in_background=true) | <admin scope files> | summary text + status-ic-a.md |
> | IC-B | Agent(subagent_type="general-purpose", run_in_background=true) | <customer-portal scope files> | summary text + status-ic-b.md |
> | QA | Agent(subagent_type="Explore", run_in_background=true) | qa-journeys.md, status-qa.md | summary text |
>
> **Spawning IC-B with a fix dispatch:**
> ```
> 1. Manager writes the task to .multisession/dispatch-ic-b.md
> 2. Manager calls:
>    Agent(
>      description="IC-B portal fix - <one-line>",
>      subagent_type="general-purpose",
>      prompt="You are IC-B (customer-portal scope) per CLAUDE.md's 🧑‍✈️ section. Read .multisession/dispatch-ic-b.md and execute. Only edit customer-portal-scope files (per the scope table in CLAUDE.md). Never run vercel deploy. Write progress to .multisession/status-ic-b.md when done.",
>      run_in_background=true
>    )
> 3. Manager continues with other work (other subagents, preview deploy, etc.). When IC-B completes, the harness notifies Manager.
> 4. Manager reads status-ic-b.md (or the Agent return summary), triages, dispatches next step.
> ```
>
> **Parallel spawn:** if IC-A and IC-B work is independent, call BOTH Agents in the SAME message — they run in parallel and both notify Manager independently.
>
> **Hard rules:**
> - Manager never edits code (discipline). All edits go through a subagent dispatch.
> - ICs never deploy. Only Manager runs `vercel deploy` (preview is fine; prod only on the owner's literal "ship to prod" phrase — see guardrail above).
> - QA never edits code. QA reads + reports findings; Manager triages back to ICs.
> - Subagent prompts must explicitly call out their scope so they don't drift.
> - Dispatch + status files are the audit trail. Even though the Agent tool returns a summary, write status files too — the owner and future sessions read them.
```

(See `templates/protocol.md` for the full template with placeholders.)

---

## Hard rules

- **Never overwrite an existing CLAUDE.md without merging.**
- **Never decide roles for the user unilaterally.** Ask via `AskUserQuestion` for the role list + ownership.
- **Don't deploy anything as part of this skill.** Writing files only.
- **Preserve the `.multisession/` audit history** when migrating from v1.
- **Explain the "why"** if adding a Vercel guardrail — production deploys racing across parallel workers are the canonical reason for the gate.

## Sister skill

`multisession` (v1, multi-tab) — keep for projects that genuinely need long-lived parallel sessions. Most projects don't.
