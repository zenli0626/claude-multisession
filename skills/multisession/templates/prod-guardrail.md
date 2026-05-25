<!--
  Production-deploy guardrail fragment. Substituted in for {{PROD_GUARDRAIL}}
  when the project has a `.vercel/project.json`. Omitted otherwise.
-->

> ## ⚠️ Production deploys require explicit owner approval
>
> **{{PROD_URL}}** is the live site (may serve real users / real money). **Never run `vercel deploy --prod`, `vercel --prod`, or any production-target deploy without the project owner typing the literal phrase `"{{SHIP_PHRASE}}"` in the current conversation.**
>
> Safe testing paths:
> - `vercel dev` → `localhost:3000` (local only)
> - `vercel deploy --yes` (no `--prod`) → preview `*.vercel.app` URL (not aliased to {{PROD_URL}})
>
> If you wrap the `vercel` CLI with a guard script that blocks `--prod` unless an explicit env var is set, treat the guard as belt-and-suspenders only — it can be bypassed (e.g. via an absolute path to the real binary), so **the rule is stronger than the guard**.
>
> Why: in a past incident a WIP change shipped to production because a concurrent Claude session ran `vercel deploy --prod` while another session had in-progress changes on disk. The literal-phrase gate exists to prevent exactly that.
