# .multisession/

Coordination state for the Manager+Subagents pattern defined in `../CLAUDE.md` (🧑‍✈️ section).

- `manager-log.md` — **Append-only.** Manager's running log of decisions, dispatches, integration notes. The owner / future sessions read this to pick up where you left off.
- `dispatch-{role}.md` — Current task brief for each role. Manager overwrites per dispatch. The subagent reads this and executes.
- `status-{role}.md` — Latest status report from each role. Subagent overwrites on completion.
- `qa-journeys.md` (if QA exists) — **Append-only** catalog of every user journey worth testing, built up by QA in PM-mode and reused across QA-mode cycles.

**Convention:** overwrite, don't append, *except* the two append-only files above. Each file holds current state, not history.

**For workflows that need history**, Manager writes timestamped entries to `manager-log.md` after each meaningful step.

**Why files instead of just Agent tool returns?** Because:
- Future sessions (after context compression or a fresh tab) need to read this state to resume.
- Subagent returns are summaries; status files can be detailed line-anchored evidence.
- The owner can read these directly to inspect or debug coordination.
