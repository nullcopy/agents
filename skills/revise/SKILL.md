---
name: revise
description: Confirm the fork point and propose a cleaner commit series when asked to reorganize, split, squash, or improve the commit history of a PR or branch for review.
---

## Confirm the fork point

1. Identify the PR or branch to study; use the current branch if none is specified. For a PR, read its title, description, and base and head metadata. Resolve the base in the target repository and the head in its actual repository, which may be a fork. For a branch, use the user's target if given, then an associated PR's base or a clearly identifiable integration branch. A tracking branch may just be the remote copy of the feature branch; ask if the target is unclear.
2. Fetch missing history as needed and pin the target tip and head by SHA. If the repository is shallow and lacks the relevant ancestry, obtain that history before choosing a boundary.
3. Run `git merge-base --all <target-tip> <head>` and inspect the commit graph around the result. A merge base can reflect a later merge from the target rather than the original branch point. If the target was rewritten, `git merge-base --fork-point <target-ref> <head>` can help when the target ref's reflog contains the old tip. Treat it as evidence and explain any disagreement with the graph. If there are multiple plausible boundaries, show them and ask the user to choose.
4. Present the target ref, head SHA, and proposed fork point (SHA and subject), with a brief explanation. Check that the chosen fork point is an ancestor of the head with `git merge-base --is-ancestor <fork> <head>`. Wait for explicit confirmation of that SHA before analyzing the series. A fork point explicitly supplied by the user counts as confirmed once validated.

## Study the series

5. Read the full history and cumulative diff using the confirmed fork point and pinned head:
   ```sh
   git log --reverse --topo-order <fork>..<head>
   git diff --find-renames <fork> <head>
   ```
   Read each commit's patch and enough surrounding code and tests to understand its purpose and dependencies. Inspect merge parents and any conflict resolutions; distinguish imported target changes from topic changes and account for both in the proposal.
6. Group changes by intent. Fold fixups into the changes they complete, split mixed-purpose commits where the pieces make sense on their own, and separate mechanical edits from behavior changes when that makes the latter easier to review. Keep relevant tests and docs with the changes they cover.
7. Order prerequisites before their consumers so each commit is reviewable and each intermediate state can build and pass relevant tests. Avoid changes that a later commit immediately undoes. Preserve the confirmed starting point and the exact final tree, including any changes carried by merges. If a merge or dependency prevents a clean split, explain why and recommend keeping the changes together.

## Present the proposal

8. Report the confirmed fork point and reviewed head. For each proposed commit, in order, give its subject, what it changes, the original short SHAs and relevant paths or hunks it draws from, and why it belongs there. Account for any original commits that disappear as standalone commits.
9. Flag ordering constraints and checks needed to validate intermediate states and final tree equivalence if the proposal is applied. Recommend keeping the existing series if reorganizing it would not make review easier.
10. Deliver the proposal in the conversation. Leave the worktree and branch history untouched.
