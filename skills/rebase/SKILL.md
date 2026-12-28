---
name: rebase
description: Preview and rebase a GitHub pull request when asked to update its branch, with optional force-push and compare comment.
---

## Inspect and choose delivery

1. Read applicable repository instructions and inspect the PR:
   ```sh
   gh pr view <n> --repo <pr-repo> --json state,headRefOid,headRefName,headRepository,baseRefName,maintainerCanModify
   ```
   Pin `headRefOid` as `<before>`, the head repository's `nameWithOwner` as `<head-repo>`, and the raw head branch. Stop if the PR is not open or the head repository is unavailable.
2. Use a clean, separate worktree or clone; leave existing work untouched. Fetch the head from its actual repository (which may be a fork) and the base ref from the PR repository. Verify the fetched head equals `<before>` and refresh the metadata if it moved. Pin the PR base tip and the chosen target by full object ID; default to the PR base. Resolve an explicit target against its own repository or local ref. If the user means the default branch but names it incorrectly, verify `defaultBranchRef` and state the substitution; clarify a genuinely ambiguous target. Rebasing onto another branch does not retarget the PR.
3. Qualify every displayed branch in graphs, options, progress, and results. Resolve each repository independently: use `<remote>/<branch>` for an unambiguous local alias, `<owner>/<repo>:<branch>` for a missing or ambiguous alias or public GitHub output, and `local:<branch>` for a local-only branch. Keep raw refs and full IDs for Git and API calls. Verify the push URL as well as the fetch URL before using a remote alias.
4. Save the merge base of `<before>` and `<target>` as `<old-base>`; inspect competing merge bases before choosing a boundary. If the selected target is already an ancestor of `<before>`, report up to date and finish without a form, push, or comment.
5. Show the PR number, ahead/behind counts from `git rev-list --left-right --count "$before...$target"`, and a fenced monospace graph above the form. Resolve `<skill-dir>` from this `SKILL.md`:
   ```sh
   "<skill-dir>/../_shared/scripts/commit-graph.sh" "$target" "$before" "$old_base" "$target_label" "$head_label" --rebase
   ```
   Use unambiguous short IDs for display. For example:
   ```text
   PR #42 · 2 ahead · 1 behind
   * 6db513b (head: origin/feat/cache) Handle invalidation
   | * f83ac91 (target: upstream/main) Update dependencies  ◀ REBASE ONTO
   * | ca59f29 Introduce response cache
   |/
   * 64cd7c6 Refactor request handling  ◀ FORK POINT
   ```
6. Group outstanding choices in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit). Without forms, ask together in one chat message. Skip explicit answers and inapplicable options; proceed if all choices are explicit. Dismissal cancels the rebase.
   - **Target** — Pinned PR base tip (e.g. `upstream/main @ f83ac91`, recommended) or custom branch.
   - **Push** — Name the qualified destination (e.g. `origin/feat/cache`). Offer Force-push + comment (recommended for a target in a GitHub repository), Force-push, and Local only. Require explicit approval to push.
   - **Instructions** — None or custom.
7. If a custom target changes the comparison, resolve it, fetch if remote, and pin it, then recompute the old base and show the refreshed counts and graph. Apply the no-op check again. Ask again only for a material change, ambiguity, or blocker, such as a local-only target with a compare comment selected.

## Rebase and verify

8. Rebase on a usable local branch starting at `<before>`:
   ```sh
   git rebase --no-update-refs --onto "$target" "$old_base"
   ```
   Inspect merge commits first; use `--rebase-merges` when topology needs to survive and verify any merge resolutions. Resolve straightforward conflicts while preserving target changes and PR intent. Stage only resolved files and continue with `GIT_EDITOR=: git rebase --continue`. Do not skip commits to bypass conflicts. If a resolution needs a design decision, abort with `git rebase --abort` and report the blocker.
9. Pin the new head as `<after>`. Verify before delivery:
   ```sh
   git range-diff "$old_base..$before" "$target..$after"
   git diff "$before" "$after"
   git diff --check "$target...$after"
   git status --short
   git merge-base --is-ancestor "$target" "$after"
   ```
   Inspect the full range-diff and account for material patch changes, including conflict resolutions and changes already upstream. Run relevant checks and verify the tree is clean. Preserve the local branch on a verification failure.

## Deliver

10. For an approved push, recheck that the PR is open and the actual remote destination still has `<before>`. Send the pinned result to the existing PR head using the original PR head for the explicit lease:
    ```sh
    git push --porcelain --force-with-lease="refs/heads/$head_branch:$before" "$head_remote" "$after:refs/heads/$head_branch"
    ```
    Read the actual head repository's raw destination ref with `git ls-remote --refs` and verify it equals `<after>`, even for Force-push without a comment. On a rejected lease, permission error, or verification failure, stop publication and preserve the usable local branch.
11. Only for Force-push + comment, run the existing helper after a verified ref update. If Git reported the ref was already up to date, report that and skip the comment:
    ```sh
    "<skill-dir>/../_shared/scripts/force-push-comment.sh" rebase <pr-repo> <n> <head-repo> <before> <after> <target-owner>/<target-repo>:<branch>
    ```
    Pass the actual target for the public comment and full object IDs. Report comment failure separately; do not repeat a successful push to retry a comment.
12. Show the actual compact range-diff:
    ```sh
    git range-diff --no-color --no-patch "$old_base..$before" "$target..$after"
    ```
    Explain changed, added, or dropped patches only where material. Report the qualified result branch (`local:<branch>` if local only), short head ID, checks, publication status, and any relevant URLs or blockers.
