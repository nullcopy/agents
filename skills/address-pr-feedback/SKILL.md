---
name: address-pr-feedback
description: Triage and address pull request feedback when asked to handle review comments, with user-selected history and publication.
---

## Inspect and approve triage

1. Read applicable repository instructions. Identify the PR's repository as `<pr-repo>`. Read every review, inline thread, and PR comment, plus the code and context needed to judge each one:
   ```sh
   gh pr view <n> --repo <pr-repo> --json state,headRefOid,headRefName,headRepository,baseRefName
   gh api repos/<pr-repo>/pulls/<n>/reviews --paginate
   gh api repos/<pr-repo>/pulls/<n>/comments --paginate
   gh api repos/<pr-repo>/issues/<n>/comments --paginate
   ```
   Use `in_reply_to_id` to associate inline replies with their root. Pin `headRefOid` as `<before>` and `headRepository.nameWithOwner` as `<head-repo>`; retain the raw head branch separately. Fetch and verify `<before>` from its actual repository and fetch the base from `<pr-repo>`. Pin the existing topic boundary; confirm it if ambiguous.
2. Show a compact fenced monospace overview with the PR, pinned short head ID, and numbered `FIX / DECLINE / DISCUSS` rows. Include `file:line` where available and a short reason; map each row to its original comment or review and inline thread root. Qualify every displayed branch independently against its repository: use `<remote>/<branch>` for an unambiguous local alias, `<owner>/<repo>:<branch>` if there is no unambiguous alias or the output is public on GitHub, and `local:<branch>` for local-only work. Use full IDs and raw refs in Git and API calls.
3. Group outstanding choices in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit). Without forms, ask together in one chat message. Skip explicit answers and inapplicable options; proceed if all choices are explicit. Dismissal cancels the proposed work.
   - **Triage** — Accept or give overrides (e.g. `decline #3, fix #4`).
   - Add one tab for each genuine unresolved decision, naming the applicable row.
   - **History** — Fixups + autosquash, keep fixups, or separate commits.
   - **Publish** — Push + reply + comment (compare comment after a force-push), push only, or local only. Name the qualified destination. Make clear that publishing an autosquash will force-push; require explicit permission for that combination. Offer public delivery only for an open PR and a known destination.
   - **Instructions** — None or custom.
4. Apply the approved triage before editing or posting. Keep unresolved items blocked unless their next action is approved. Ask again only for a material change, ambiguity, or blocker.

## Make and verify the fixes

5. Make fixes in a clean, isolated checkout at `<before>`. Commit each logical change under the chosen history:
   - In fixup modes, use `git commit --fixup=<full-oid>` for the PR commit that introduced the code, or `--fixup=amend:<full-oid>` to also replace its message. Split changes across target commits where needed, and use a normal commit when no target exists.
   - In separate-commits mode, keep normal commits. Record which commits address each row. Run relevant checks and verify a clean tree.
6. Save the unsquashed candidate as `<intermediate>`. For autosquash with actual fixups, use the pinned topic boundary:
   ```sh
   GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash --no-update-refs "$base"
   ```
   Preserve any required merge topology. Resolve clear conflicts and continue; abort and report if the resolution is unclear. Pin the final head as `<after>` and verify it keeps the same base and exact tree as `<intermediate>`, has the intended history, and passes applicable checks. Skip rewriting when there are no fixups; skip pushing when there are no fixes. Keep the verified result on a usable local branch.

## Publish only as selected

7. For an approved push, recheck that the PR is open and `<before>` is still its head and the actual destination tip. Verify where the push URL resolves. Push the unsquashed or separate-commit candidate normally to the raw head ref and verify the remote now equals it:
   ```sh
   git push "$head_remote" "$intermediate:refs/heads/$head_branch"
   ```
   This publishes referenced fixups before any replies and, for autosquash, establishes the lease for the final push. Stop publication on a failed push or stale head.
8. Only for Push + reply + comment, reply to the original threads: include the verified published fixup or separate-commit IDs for fixes, a brief reason for declines, and any approved question for discussion. When all items need no fixes, recheck the PR head before replying and omit the push. Use the inline root for an inline reply; for review bodies and PR comments, identify the original comment in the PR reply:
   ```sh
   gh api repos/<pr-repo>/pulls/<n>/comments/<root-id>/replies -f body='<reply>'
   gh pr comment <n> --repo <pr-repo> --body '<reply>'
   ```
   If a reply fails, track it separately and do not repeat successful replies. Preserve the published fixups until all intended replies linking them have been posted.
9. For approved publication of an actual autosquash, recheck that `<intermediate>` is still on the destination immediately before force-pushing `<after>`. Use that verified intermediate ID as the lease, not the original head:
   ```sh
   git push --porcelain --force-with-lease="refs/heads/$head_branch:$intermediate" "$head_remote" "$after:refs/heads/$head_branch"
   ```
   Stop on a stale lease and preserve the local result. Read the actual remote ref and verify it equals `<after>`. Only for Push + reply + comment, invoke the shared helper after a verified ref update, using the original `<before>` for the compare link. Skip the comment if Git reported the ref was already up to date. Resolve `<skill-dir>` from this `SKILL.md`:
   ```sh
   "<skill-dir>/../_shared/scripts/force-push-comment.sh" address-pr-feedback <pr-repo> <n> <head-repo> <before> <after>
   ```
   Report a comment failure separately without repeating a successful push.
10. Report addressed, declined, and blocked row numbers, checks, and publication status; include relevant short commit IDs, qualified branches, and URLs. For local-only delivery, report the `local:<branch>` result and worktree.
