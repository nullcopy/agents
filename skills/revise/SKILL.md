---
name: revise
description: Propose and, with approval, rewrite the commit series of a PR or branch when asked to reorganize, split, or squash its history.
---

## Inspect and plan

1. Read applicable repository instructions. Identify the PR or branch; default to the current branch. For a PR, read its title, description, state, and base and head metadata. Fetch the target branch from the base repository and the head branch from its actual repository, which may be a fork. Check that the fetched head matches the PR metadata; resolve any mismatch before proceeding. For a branch, use the user's target, an associated PR's base, or a clearly identifiable integration branch. A feature branch's upstream is not necessarily its target.
2. Obtain enough history to inspect the full ancestry, deepening a shallow checkout if needed. Pin the actual target tip and original head by full commit ID. Before offering a push, identify the existing destination repository and ref and pin its original remote head separately from any local head. Do not offer to overwrite remote-only work or push to an uncertain destination.
   - Qualify every displayed branch in graphs, forms, progress, and results. Resolve its repository independently against local remotes: use `<remote>/<branch>` for an unambiguous alias, `<owner>/<repo>:<branch>` when there is no unambiguous alias or on GitHub, and `local:<branch>` for local-only branches. Keep raw refs and repository identities separate from display labels.
3. Inspect `git merge-base --all "$target" "$head"` and the graph. A later merge from the target can obscure the real fork; inspect the first-parent history and merge parents. Use `git merge-base --fork-point` with the target ref's reflog as evidence if the target was rewritten. Validate that the chosen fork is an ancestor of the head with `git merge-base --is-ancestor "$fork" "$head"`. Ask ahead of the proposal only if an unclear target or competing boundaries prevent an accurate proposal; show the plausible boundaries in that case.
4. Read the full history, each commit's patch, and the cumulative change:
   ```sh
   git log --reverse --topo-order "$fork..$head"
   git diff --find-renames "$fork" "$head"
   ```
   Inspect surrounding code, tests, merge parents, and conflict resolutions. Distinguish target imports from topic changes and account for both. Plan a linear series grouped by intent: fold fixups in, split separable changes, and keep tests and docs with the changes they cover. Order prerequisites first and keep each boundary buildable and testable. Keep tightly coupled changes together; recommend keeping the current series if rewriting would not improve it.

## Review together

5. Post one concise chat overview with two fenced monospace graphs above the form. Use unambiguous short hashes in chat, form questions, and final reports.
   - **Current:** Render the pinned tips and fork with the shared graph script. Resolve `<skill-dir>` from this `SKILL.md`:
     ```sh
     "<skill-dir>/../_shared/scripts/commit-graph.sh" "$target" "$head" "$fork" "$target_label" "$head_label"
     ```
   - **Proposed:** Show the linear stack newest-first, one commit subject or short description per line, with no hashes. Keep feature summaries and per-commit sourcing out of the overview and form.
6. Group the four choices in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit). Skip explicit answers and inapplicable choices; proceed if all choices are explicit. Without forms, put the graphs and outstanding questions in a single chat message.
   - **Base** — “Which commit should the revised series start from?” Offer the existing fork (recommended/default), the latest pinned target tip if it has advanced, and custom input. Label commits by short hash; include the qualified branch for the target tip. The fork is the topic's source boundary; the chosen starting commit is where to put the new series and need not be an ancestor of the original head. Clarify whether a custom commit changes the source boundary or the starting commit if unclear.
   - **Commits** — “Are the proposed commits acceptable?” Offer Approve, Request changes, and Keep current history.
   - **Push** — Name the qualified destination when available. Offer Local only (default), Force-push when a destination is known and safe, and Force-push + comment only for an associated open PR.
   - **Instructions** — “Any special instructions?” Offer None (default) and custom text.
7. Wait for explicit approval to rewrite. Rejection or dismissal cancels the rewrite. Resolve and validate any custom commit before using it. If the answers materially change the series, update the graphs and ask for approval in one refreshed form. Choosing the latest pinned target does not require another form when the shown series still applies. Require an explicit push choice before publishing.

## Rewrite and verify

8. Create the revised series from the approved starting commit on a clearly named result branch in a clean, isolated checkout. Use only approved changes and leave existing work intact. Keep the result branch if the intended local ref is checked out elsewhere or unsafe to move. Before moving any existing local ref, check that it is not checked out in any worktree and use a compare-and-swap update (`git update-ref <ref> <after> <original-head>`).
9. Verify the new ancestry, linear order, commit boundaries, and clean working tree. Run applicable checks at the commit boundaries and on the final series, including `git diff --check`. Compare final tree IDs:
   - **Same starting point:** Match the original head's exact tree, including merge resolutions.
   - **Different starting point:** Independently integrate the pinned original topic onto the approved commit, then match that reference tree. For example, use `git merge-tree --write-tree --merge-base="$fork" "$onto" "$head"` for a clean three-way integration, or independently replay the original changes in a separate scratch checkout. Account for target imports and preserve both target and topic changes. Do not treat a conflicted merge's tree as a reference. Resolve and verify conflicts independently; if the intended resolution is unclear, the trees disagree, or verification fails, preserve the local work and report the blocker before publishing.
10. Finish with the usable local branch unless a force-push was explicitly approved. For an approved push, use the pinned original remote head as the explicit lease on the actual head repository and ref:
    ```sh
    git push --force-with-lease="refs/heads/$head_branch:$before" "$head_remote" "$after:refs/heads/$head_branch"
    ```
    If the lease fails or the remote has advanced, stop and preserve the local result. Verify the remote head equals the rewritten head after pushing. If the user selected a comment on an associated PR, run the shared helper after that verification (resolve `<skill-dir>` from this `SKILL.md`):
    ```sh
    "<skill-dir>/../_shared/scripts/force-push-comment.sh" revise <pr-repo> <n> <head-repo> <before> <after>
    ```
    Pass both repositories as `owner/repo` and use full commit IDs. Do not create a PR or post a comment for a branch with no associated PR. Report comment failure separately from the push.
11. Report the qualified result branch, short head ID, checks and any blockers, and the PR/comment URLs when relevant. Use `local:<branch>` for a local-only result.
