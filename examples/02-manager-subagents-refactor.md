# Example 2 — Manager + Subagents refactor (`multisession-v2`)

**Scenario:** A real multi-file cleanup — your project's own docs (`README.md`, `CLAUDE.md`, a `docs/` file) have drifted from the codebase: a dead directory path, a removed redirect still documented, stale config references. You want it fixed *correctly* and *safely*, without editing your currently-dirty working tree.

This is the **Manager + Subagents** pattern: one session, four roles, real parallelism.

## The flow

```
Explore × 2  (parallel)  →  Plan  →  IC (in a git worktree)  →  Review
```

### 1. Manager explores — in parallel

The Manager spawns **two read-only Explore subagents in a single message** so they run concurrently, each with a different scope:

- Explore A: "find stale hosting/deploy references that contradict reality."
- Explore B: "find factual drift — dead file paths, wrong commands — and verify each against the filesystem before reporting."

Splitting the scope matters: the second agent, verifying claims against the real files, catches a **high-severity** bug (a setup command pointing at a directory that no longer exists) that a single hosting-focused pass would miss.

### 2. Plan verifies and specs the edits

A **Plan subagent** takes the combined findings, opens each referenced file to confirm the exact current text, and emits a deterministic edit spec — `old_str → new_str` per file. Crucially, it re-checks claims against the live repo (e.g. greps for the actual config values) instead of trusting Explore's summary, so the edits use real values, not guesses.

### 3. IC executes — in an isolated worktree

Because the main checkout has unrelated uncommitted work, the Manager creates a **git worktree** off `HEAD` and points the **IC subagent** at it:

```bash
git worktree add ../proj-cleanup -b chore/doc-hygiene HEAD
```

The IC applies the verified edits there and commits. The dirty main checkout is never touched — parallel work with zero risk to in-flight changes.

### 4. Review — independent eyes

A separate **Review subagent** (fresh context) reads the diff and *re-verifies* — re-greps the config, confirms the dead path is gone, checks nothing was over-deleted. Not the IC grading its own homework: a genuinely independent pass.

### 5. Manager integrates

Manager reports the result and hands you a branch to merge — nothing pushed, nothing deployed without your say-so.

---

## Why this beats doing it serially

It isn't mainly about speed — dispatching four roles has real overhead. The win is **quality + safety**:

- **Parallel discovery** finds more (two scopes, non-overlapping findings).
- **Plan-as-its-own-role** prevents hallucinated edits (verify, don't guess).
- **Worktree isolation** means parallel work can't corrupt your current branch.
- **Independent review** catches what the author misses.

The `.multisession/` files (`manager-log.md`, `dispatch-*.md`, `status-*.md`) keep the whole run auditable and resumable if your session is compacted mid-flight.

> ⚠️ Reach for this on **larger, parallelizable, or risky** work. For a trivial single-file edit, the orchestration costs more than it saves — just edit the file.
