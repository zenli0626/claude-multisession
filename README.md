# multisession

**Coordination skills for running Claude Code in parallel — without sessions stomping on each other.**

Two [Claude Code](https://claude.com/claude-code) skills that scaffold a lightweight coordination protocol so multiple streams of agent work on one repo stay isolated, auditable, and safe to ship:

- **`multisession`** (v1) — the *multi-tab* pattern: 2+ Claude sessions in separate terminal tabs, each owning a scope.
- **`multisession-v2`** — the *Manager + Subagents* pattern: one session orchestrates background subagents. **Use this for most projects.**

Both add a protocol section to your project's `CLAUDE.md` and a `.multisession/` directory of dispatch/status files, so coordination state survives context compaction and fresh sessions.

---

## The problem

Run more than one stream of Claude work against a single repo and you hit the classic concurrency bugs — just with agents instead of threads:

- **Lost edits** — two streams touch the same file; last write wins, work vanishes.
- **Racing deploys** — one stream ships another's half-finished work to production.
- **Test-data collisions** — both seed the same fixture and trip a unique constraint.
- **Scope creep** — a "quick fix" in another stream's territory becomes a merge nightmare.

These skills impose just enough protocol — explicit scope ownership, dispatch/status files, and a production-deploy guardrail — to make parallel agent work safe.

---

## Two patterns

```mermaid
flowchart LR
  subgraph V2["multisession-v2 — Manager + Subagents (default)"]
    direction TB
    U2([you]) --> Mgr[Manager<br/>one session]
    Mgr -. dispatch .-> ICA[IC-A]
    Mgr -. dispatch .-> ICB[IC-B]
    Mgr -. dispatch .-> QA[QA]
    ICA -- status --> Mgr
    ICB -- status --> Mgr
    QA  -- status --> Mgr
    Mgr ==> Ship[(integrate · deploy)]
  end

  subgraph V1["multisession — multi-tab"]
    direction TB
    U1([you]) --> T1[Tab 1<br/>scope: admin]
    U1 --> T2[Tab 2<br/>scope: portal]
    T1 -. claims .-> Lock[(CLAUDE.md<br/>scope table)]
    T2 -. claims .-> Lock
  end
```

| | `multisession-v2` (Manager + Subagents) | `multisession` (multi-tab) |
|---|---|---|
| Sessions | **One** | 2+ terminal tabs |
| Parallelism | Background subagents (Agent tool) | Separate human-driven tabs |
| Hand-off | Auto — harness notifies Manager | Manual — you relay between tabs |
| Best for | **Most projects** | Long-lived / multi-day parallel work, or pairing with a human who owns a tab |

If you're unsure, use **v2**. v1 exists for the genuine multi-tab case.

---

## Install

```bash
git clone https://github.com/zenli0626/claude-multisession.git
cd claude-multisession
./install.sh
```

This copies both skills into `~/.claude/skills/`. Open Claude Code and the `/multisession` and `/multisession-v2` skills are available.

(Custom skills dir? `CLAUDE_SKILLS_DIR=/path ./install.sh`.)

---

## Quickstart

In any project, from a Claude Code session:

```
/multisession-v2 init
```

It asks for your **master goal**, the **roles** you want (default `Manager + IC + QA`), and **which files each role owns**, then:

1. Appends a **Manager + Subagents protocol** section to your `CLAUDE.md` (creating it if absent).
2. Scaffolds `.multisession/` with the coordination files:

```
.multisession/
  manager-log.md        # append-only: Manager's decisions / dispatches / integration notes
  dispatch-<role>.md    # current task brief per role (Manager overwrites)
  status-<role>.md      # latest status per role (subagent overwrites)
  qa-journeys.md        # append-only catalog of journeys worth testing (if QA exists)
```

From then on: Manager reads, plans, dispatches subagents, integrates, and ships — and the files keep the coordination state so any future session can pick up exactly where you left off.

For genuinely multi-tab work, use `/multisession init` instead (same discipline, scope-ownership table in `CLAUDE.md`).

---

## What you get

- **Scope ownership** written into `CLAUDE.md` — every stream knows what it may touch and what to hand off.
- **A production-deploy guardrail** (auto-added for Vercel projects) — a deploy requires a literal authorization phrase, so no stream ships another's WIP by accident.
- **Durable coordination state** — `.multisession/` files mean compaction or a fresh tab doesn't lose the plan.

---

## When NOT to use it

- **Single-role work.** Plain `Agent(...)` calls (v2) or one session (v1) are fine; skip the scaffolding.
- **Trivial changes.** The protocol overhead should be smaller than the work itself.

---

## Examples

Two worked walkthroughs in [`examples/`](./examples):

- [`01-multi-tab-parallel.md`](./examples/01-multi-tab-parallel.md) — two tabs splitting an app into `admin` and `customer-portal` scopes.
- [`02-manager-subagents-refactor.md`](./examples/02-manager-subagents-refactor.md) — one Manager running Explore → Plan → IC (in a git worktree) → Review for a real multi-file refactor.

---

## License

MIT — see [LICENSE](./LICENSE).
