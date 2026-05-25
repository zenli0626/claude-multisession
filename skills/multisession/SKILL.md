---
name: multisession
description: Bootstrap a project for parallel Claude sessions that work toward a shared master goal without stomping on each other. Adds a CLAUDE.md section with a file-scope ownership table, a new-session onboarding template, and (for Vercel projects) a production-deploy guardrail. Use when you want to run 2+ terminal-tab Claude sessions on the same repo, or when a fresh session opens and needs to claim a scope before doing work.
usage: /multisession [init | claim | status]
---

# multisession

This skill supports a workflow where you run multiple Claude Code sessions in parallel terminal tabs, each working on a different feature toward one master goal (e.g. "a web app with admin + customer-portal areas" → admin tab in one session, customer portal in another). New ideas often spawn a new session so the current context stays focused.

This skill exists because parallel sessions on one working tree can:
- **Stomp on each other's edits** — last-write-wins corrupts work in shared files
- **Race to deploy** — one session ships another's WIP to production (in one real case a concurrent session deployed while another had in-progress changes on disk)
- **Collide on test data** — both seed `test-customer@…` and hit a unique-constraint error
- **Cross scope by accident** — a "small fix" in another session's territory creates a merge nightmare

The skill bootstraps a coordination protocol so this doesn't happen.

---

## Subcommands

### `/multisession init`

Default action. Adds the parallel-session protocol to the current project's `CLAUDE.md`.

**Pre-flight checks (do these in parallel before asking the user anything):**
1. `pwd` — what's the working directory?
2. Is there a `CLAUDE.md` here? (`ls CLAUDE.md`) If yes, read it — we'll append/merge, not overwrite.
3. Is this a Vercel project? (`ls .vercel/project.json` — if present, we add a prod-deploy guardrail block)
4. Is `pwd` the actual project root or a parent container? Heuristic: if there's no `package.json` / `index.html` / `.git` here but there IS a single subdirectory with those, it's a container.
5. List immediate subdirectories so you have hints for scope suggestions.

**Then ask the user (use `AskUserQuestion`, one question per concern):**

a. **Master goal in one sentence.** What's the project trying to accomplish overall? This goes at the top of the protocol section.

b. **Scopes.** What independent areas exist? Examples:
   - "admin / customer-portal / shared-ui"
   - "frontend / backend / docs"
   - "feature-A / feature-B / infra"
   - 2-4 distinct scopes is typical. Use multi-select or free text via "Other".

c. **For each scope: which files/dirs does it own?** Either prompt the user explicitly, or propose a split based on the subdirectory listing and have them confirm.

d. **Production guardrail (only if Vercel project detected).** Confirm production URL + the literal phrase that authorizes a prod deploy (default: `"ship to prod"`).

**Build the protocol section:**
- Read `templates/protocol.md` (the main scaffold with placeholders).
- For `{{PROD_GUARDRAIL}}`:
  - If `.vercel/project.json` exists: read `templates/prod-guardrail.md`, substitute `{{PROD_URL}}` and `{{SHIP_PHRASE}}` inside it, then inline the resulting block where `{{PROD_GUARDRAIL}}` appears in `protocol.md`.
  - If no Vercel project: replace `{{PROD_GUARDRAIL}}` with an empty string (delete that line).
- For `{{SCOPE_TABLE}}`: build a markdown blockquote table from the user's scope answers. Each row is `> | scope-name | Owns: `file/dir list` | Hands off: `file/dir list` |`. Wrap in the blockquote prefix `> ` since the surrounding section uses `>` as a callout.
- For `{{MASTER_GOAL}}`: the one-sentence answer the user gave.

**Inject:**
- If `CLAUDE.md` exists in the project root, **append** the protocol section. Don't overwrite existing content. Place it near the top — under any "Project context" / opening paragraph, but above the bulk of the file.
- If `CLAUDE.md` doesn't exist, create one with just the protocol + a short "Project: {{MASTER_GOAL}}" header.
- If the working dir is a container folder (heuristic above), ALSO create a parent breadcrumb using `templates/parent-breadcrumb.md` substituted with the project subdirectory's absolute path.

**Confirm:** echo back the diff to the user, show absolute paths of edited files, and remind them to share `/multisession claim <scope>` with any other running sessions.

---

### `/multisession claim [scope-name]`

Use this when a fresh Claude session opens in a multisession-aware project and needs to declare scope. Often the session itself runs this on first user message.

**Steps:**

1. Read `CLAUDE.md` in the current directory (or in the parent if there's a breadcrumb pointing inward).
2. Extract the scope names from the protocol's scope table.
3. If the user passed `[scope-name]`:
   - Validate it matches a row in the table. If not, list valid scopes and stop.
4. If no scope passed:
   - Use `AskUserQuestion` to show the available scopes + descriptions, let the user pick.
5. Output the scope-declaration message **back to the user** so they can verify before you proceed:

   > "I'm working in the **[scope]** scope. I'll edit: `<files from the Owns column>`. I'll hand off: `<files from the Hands off column>`. I won't run `vercel deploy --prod` (or whatever the deploy guardrail says). Ready for the task."

6. Internally remember the scope for the rest of the session. If a task drifts into another scope's files, **stop and ask the user** rather than fixing sideways.

---

### `/multisession status`

Best-effort listing of active Claude sessions on this machine + their claimed scopes.

**Steps:**

1. Run `ps -ef | grep "claude --output" | grep -v grep` and parse the PIDs.
2. For each session, try to identify:
   - Working directory (via `lsof -p <pid> -d cwd` — may need permission)
   - Start time (from `ps -o lstart`)
   - Resume session ID (from command-line args — grep for `resume <uuid>`)
3. If a `.multisession.json` file exists in the current project's root, read it for currently-claimed scopes (sessions write here on `/multisession claim` if they choose to — feature not required but useful).
4. Report a table: PID | started | cwd | scope (if known).
5. Flag detached sessions (TTY = `??`) — those are zombies from closed terminals; safe to kill if their work isn't needed.

Implementation note: scope-tracking via `.multisession.json` is optional polish for v2 — the v1 of this skill skips it. Just list the sessions.

---

## When to invoke (proactively)

You don't usually invoke this skill on your own — the user invokes it. Two exceptions where you should suggest it:

- The user just complained about two sessions stepping on each other.
- The user says "I want to open a new session for [some idea]" while already in an active session on the same repo. Suggest `/multisession init` if the project doesn't have a CLAUDE.md scope block yet.

## When NOT to invoke

- The project is single-session and likely to stay that way. Don't add coordination overhead nobody needs.
- The project already has a multisession protocol section (check for the `🧭 Parallel-session file scope` heading). Tell the user it's already set up; ask if they want to edit the scope table.

## Hard rules

- **Never overwrite an existing `CLAUDE.md` without merging.** Append the protocol section, don't replace.
- **Never decide scopes for the user unilaterally.** Always ask via `AskUserQuestion` for the scope names + ownership.
- **Don't deploy anything as part of this skill.** Even if you detect a Vercel project, you're only writing files. Deploys are out of scope.
- **Explain the "why"** if adding a Vercel guardrail — production deploys racing across parallel sessions are the canonical reason for this skill.
