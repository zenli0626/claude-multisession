### Concrete spawn examples for this project

**Spawn IC-{ROLE_LETTER} ({ROLE_NAME}) with a task:**

1. Write the dispatch to `.multisession/dispatch-ic-{role_letter}.md`:
   ```markdown
   # Dispatch → IC-{ROLE_LETTER} ({ROLE_NAME})

   ## Current task
   <what to do — be specific, line-anchored if you can>

   ## Files in scope
   {{OWNED_FILES}}

   ## Out of bounds
   - Anything outside the scope above
   - Shared chrome (call out specifically)
   - No `vercel deploy` of any kind

   ## Done when
   <acceptance criteria, what status-ic-{role_letter}.md should say>
   ```

2. Spawn:
   ```
   Agent(
     description="IC-{ROLE_LETTER}: <one-line task>",
     subagent_type="general-purpose",
     prompt="You are IC-{ROLE_LETTER} ({ROLE_NAME} scope) per CLAUDE.md's 🧑‍✈️ section. Read .multisession/dispatch-ic-{role_letter}.md and execute. Only edit files in your role's Owns column from the role table. Never run `vercel deploy`. Write progress to .multisession/status-ic-{role_letter}.md when done.",
     run_in_background=true
   )
   ```

**Spawn QA in PM-mode (journey enumeration):**

```
Agent(
  description="QA PM-mode: enumerate journeys for <feature>",
  subagent_type="Explore",
  prompt="You are QA in PM-mode per CLAUDE.md's 🧑‍✈️ section. Read .multisession/dispatch-qa.md (which I just wrote). Enumerate every user journey for the listed scope into .multisession/qa-journeys.md (append-only). Then summarize to .multisession/status-qa.md. Do NOT execute any journeys this turn — PM-mode is mapping only.",
  run_in_background=true
)
```

**Spawn QA in QA-mode (execute against preview):**

```
Agent(
  description="QA execute against <preview-url>",
  subagent_type="Explore",
  prompt="You are QA in QA-mode per CLAUDE.md's 🧑‍✈️ section. Read .multisession/dispatch-qa.md (which has the preview URL + scope). Execute the listed journeys from .multisession/qa-journeys.md against the preview. File pass/fail/severity into .multisession/status-qa.md with repro steps for failures.",
  run_in_background=true
)
```

**Parallel spawn (IC-A + IC-B independent fixes):** Manager writes BOTH dispatch files, then calls Agent twice in the same message (single block with two tool calls). Both run in parallel, both notify Manager independently on completion.
