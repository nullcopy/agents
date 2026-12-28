---
name: dagny-threading
description: Plan and prioritise work from a Dagny board on the main thread and delegate each independent unit to a background subagent.
---

1. Plan on the main thread; do not execute there. Read the board and decide what matters:
   - projects and their linked repos (`list_projects`, `list_project_repos`)
   - unblocked, high-value work and its order (`get_priority_tasks`, `list_tasks`)
   - dependencies and blockers to resolve before delegating (`get_task`, `list_transitions`)
   Stop at the point where the next action is real work.

2. Split the plan into units. One unit is a task, or a group of tasks that touch no shared files and can run at the same time.

3. Before dispatch, show a compact fenced monospace preview: dependency edges (e.g. `D-12 → D-13` means `D-13` waits for `D-12`), groups that can run in parallel, and blocked tasks with their blockers. Do not dispatch a blocked task.

4. Group outstanding priorities and model selection in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit), or ask together in one chat message. Skip explicit answers. Dismissal cancels the proposed dispatch.
   - **Model** — Before any children launch, choose one model for the dispatch, even if priorities are resolved. Skip the tab if the user already chose a model or no children will launch. Offer Inherit current model, eligible OpenCode favorites, and native custom `providerID/modelID[#variant]` using the [subagent model selection procedure](../_shared/references/subagent-models.md).

5. Give every dispatched unit its own worktree and branch before spawning it. Assign one owner per unit; two subagents must never share a worktree, branch, or files. In previews, choices, progress, and reports qualify displayed branches independently against their repositories: `<remote>/<branch>` for an unambiguous local alias, `<owner>/<repo>:<branch>` for a missing or ambiguous alias or on GitHub, and `local:<branch>` for a local-only branch. Keep raw refs for Git and API calls.

6. Validate the selected model and any variant for the dispatch before launching. Spawn one background subagent per unit with standalone context. Pass the same validated override to every child or omit it for inheritance. Use [the subagent brief](references/brief.md). Require subagents to report blockers instead of expanding scope. Red CI, a merge conflict, an unclear brief, or a decision that is not theirs comes back to the main thread.

7. Do next-step planning and non-overlapping work on the main thread while subagents run. Keep heavy reading, building, and long tool output inside the subagents.

8. Verify each result against its brief before accepting it, and reconcile conflicting output yourself. Collect PR, review, and issue URLs. Update task status and dependencies as work lands (`update_task`, `update_note`).

9. Report a compact table with task, status, artifact, and blocker columns. Include running and blocked tasks alongside verified results.
