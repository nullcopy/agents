---
name: skill-author
description: Create or edit a skill in the nullcopy/agents repo when asked to write or improve an agent skill.
---

Write `skills/<name>/SKILL.md` in the nullcopy/agents repo. If its location is unclear, ask.

Rules (token budget matters; every skill's description is loaded into every session):
- Frontmatter: only `name` (kebab-case, matches folder) and `description`. Other fields are dropped by some agents.
- `description`: one sentence, what it does plus when to use it. No filler.
- Body: under ~100 lines. Imperative steps, no background or motivation.
- Detail an agent needs only sometimes goes in `references/<topic>.md`, linked from the body with when to read it.
- Deterministic work goes in `scripts/`; tell the agent to run the script, not read it.
- Agent-neutral: no tool names or paths specific to one agent unless the skill is for that agent.
- One skill per job. Prefer editing an existing skill over adding a near-duplicate.

For decisions, write the interaction directly into the relevant skill:
- Inspect first. Put only evidence needed for the decision in a compact fenced monospace overview above the form. Use unambiguous short IDs for display and full object IDs for Git, APIs, leases, and compare URLs.
- Qualify every displayed branch in graphs, forms, progress, results, and examples. Resolve each repository independently: use `<remote>/<branch>` for an unambiguous alias, `<owner>/<repo>:<branch>` when the alias is missing or ambiguous or the output is public on GitHub, and `local:<branch>` for local-only branches. Keep display labels separate from raw refs.
- Group outstanding choices in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit). Without forms, ask together in one chat message. Skip explicit answers and inapplicable options; proceed when all choices are explicit.
- For a skill that delegates to subagents, include model selection in its existing form before dispatch. Use the shared [subagent model selection procedure](../_shared/references/subagent-models.md) for exact IDs, live OpenCode favorites, custom variants, and portable fallback. Put the validated selection on the actual launcher call, omit the override for inheritance, and never substitute silently.
- Honor explicit choices. Dismissal cancels the proposed action. Ask again only for a material change, unresolved ambiguity, or blocker. Keep recommendations separate from permission to publish.
- Report results, checks, and blockers briefly. Omit feature narratives and repeated tool output. Keep `evening-journal` conversational, with one question at a time.

Commit with a message naming the skill.
