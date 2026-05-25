# QA journey catalog

> Append-only catalog of every user journey worth testing. Built up by QA in PM-mode. Never overwrite — only add new sections with a date heading. Old journeys stay valid; reuse them in future QA cycles.

Each entry uses this shape:

```
### J<n> — <one-line journey name>
**Persona:** <new user / returning user / admin / anon visitor / etc.>
**Goal:** <what they're trying to accomplish>
**Happy path:**
  1. <step>
  2. <step>
  ...
**Edge cases / variations:**
  - <case 1>
  - <case 2>
**Expected outcome:** <observable success criteria>
**Risk if broken:** <real-money loss / data leak / silent failure / cosmetic only / etc.>
```

---

(empty — first PM-mode pass populates this)
