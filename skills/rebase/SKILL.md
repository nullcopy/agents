---
name: rebase
description: Rebase a GitHub pull request onto the latest target branch, force-push with an explicit lease, and leave a before/after compare comment when asked to rebase or update a PR branch.
---

1. Inspect the PR and repository:
   ```sh
   gh pr view <n> --repo <base-owner>/<base-repo> --json state,headRefOid,headRefName,headRepository,baseRefName,maintainerCanModify
   gh repo view <base-owner>/<base-repo> --json defaultBranchRef
   ```
   Save `headRefOid` as `<before>` and the head repository's `nameWithOwner` as `<head-repo>`. Stop if the PR is closed or its head repository is unavailable.
2. Choose the target the user requested; otherwise use the PR's base branch. If they call the default branch `main` but it is named `master`, confirm that from repository metadata and state the substitution. Ask if the target remains ambiguous. Do not retarget the PR or address review feedback unless requested.
3. Read applicable repository instructions. Use a clean checkout of the PR head, in a separate worktree or clone if necessary; leave existing work untouched. Fetch the head branch from its actual repository and the target from the base repository. Verify the checked-out head equals `<before>`; if it changed, refresh the metadata before proceeding.
4. Record the fetched target as `<target>` and the old merge base:
   ```sh
   git merge-base <before> <target>
   ```
   Save the result as `<old-base>`. If `<target>` is already an ancestor of the PR head, report that no rebase is needed; do not force-push or post a success comment.
5. Inspect merge commits first if they contain changes or topology that a plain rebase would lose. Rebase onto the fetched target:
   ```sh
   git rebase <target>
   ```
   Resolve straightforward conflicts while preserving both upstream changes and PR intent, then stage only the resolved files and continue with `GIT_EDITOR=: git rebase --continue`. Do not skip commits to bypass conflicts. If a resolution needs a design decision, abort with `git rebase --abort` and report instead of pushing.
6. Verify the result before pushing:
   ```sh
   git range-diff <old-base>..<before> <target>..HEAD
   git diff <before> HEAD
   git diff --check <target>...HEAD
   git status --short
   git merge-base --is-ancestor <target> HEAD
   ```
   Explain any patch changes caused by conflict resolution or commits already present upstream. Run relevant repository checks and report unavailable tools or failures. Keep the working tree clean; do not commit regenerated changes unrelated to the rebase.
7. Save `git rev-parse HEAD` as `<after>`, then push to the existing PR branch in its head repository:
   ```sh
   git push --force-with-lease=refs/heads/<head-branch>:<before> <head-remote> HEAD:refs/heads/<head-branch>
   ```
   Use the explicit saved SHA in the lease, not an unconditional force or a tracking ref that a background fetch can advance. If the lease fails, stop and inspect the new remote commits; do not overwrite them. If permission is denied, report the blocker and preserve the local rebased branch. Do not create a replacement PR or branch without permission.
8. After the push succeeds, verify the PR's `headRefOid` equals `<after>`. Leave one concise PR comment with the actual target branch and a two-dot compare in the head repository, which contains both commits:
   ```sh
   gh pr comment <n> --repo <base-owner>/<base-repo> --body 'Rebased onto the latest <target-branch> and force-pushed ([view diff](https://github.com/<head-repo>/compare/<before>..<after>)).'
   ```
   Never post a success comment after a failed push. If the comment fails, report that separately without repeating the push.
9. Report the PR URL, final head, checks, and comment URL, or the blocker and location of the preserved branch.
