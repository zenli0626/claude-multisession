# Example 1 — Multi-tab parallel work (`multisession`)

**Scenario:** A web app you want to push forward on two fronts at once — the **admin** area and the **customer-portal** area — using two Claude Code sessions in separate terminal tabs, without them clobbering each other.

## 1. Bootstrap the protocol

In tab 1, from the project root:

```
/multisession init
```

It runs pre-flight checks (is this the repo root? a Vercel project? existing `CLAUDE.md`?), then asks:

- **Master goal:** *"Ship the v2 dashboard — admin tools + customer self-service portal."*
- **Scopes:** `admin`, `customer-portal`, `shared-ui`
- **Ownership per scope** (it proposes a split from your folder layout; you confirm):

| Scope | Owns | Hands off |
|---|---|---|
| `admin` | `app/admin/**`, `api/admin/**` | `components/ui/**` |
| `customer-portal` | `app/portal/**`, `api/portal/**` | `components/ui/**` |
| `shared-ui` | `components/ui/**`, `app/layout.tsx` | — |

- **Prod guardrail** (Vercel detected): production URL + the literal phrase that authorizes a deploy (default `"ship to prod"`).

This appends a **scope-ownership table** to `CLAUDE.md`. Both tabs now read the same rules.

## 2. Each tab claims a scope

Tab 1 opens and says: *"I'm taking the `admin` scope."* Tab 2: *"I'm on `customer-portal`."* Each session works only inside its owned paths. If a task needs a `shared-ui` change, the session **hands it off** rather than editing across the line — it notes the need, and whoever owns `shared-ui` makes the change.

## 3. The collision that doesn't happen

Tab 2 needs a tweak to `components/ui/Button.tsx`. That's `shared-ui`, not `customer-portal`. Instead of editing it (and racing tab 1), tab 2 writes a one-line hand-off note and pings you. You make the shared change in one place — no last-write-wins corruption.

## 4. Shipping safely

Tab 1 finishes the admin work and wants to deploy. The prod guardrail means it won't run `vercel --prod` until you type the literal phrase **`ship to prod`**. Tab 2's half-finished portal work can't be shipped by accident from tab 1.

---

**The point:** two streams, one repo, zero clobbering — because scope ownership is written down and a deploy needs a conscious, literal go-ahead.
