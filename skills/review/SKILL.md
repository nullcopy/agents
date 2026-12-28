---
name: review
description: Review a pull request when asked by checking claimed fixes, design, safety, correctness, and duplication, with optional GitHub publication.
---

1. Read everything before judging anything:
   ```sh
   gh pr view <n> --repo <pr-repo> --json title,body,headRefOid,headRefName,headRepository,baseRefName
   gh pr diff <n> --repo <pr-repo>
   ```
   Pin the full `headRefOid` and verify the diff and code you inspect match it. Use a clean checkout or isolated worktree to read code in context. Qualify any displayed branch independently against its repository: `<remote>/<branch>` for an unambiguous local alias, `<owner>/<repo>:<branch>` for a missing or ambiguous alias or on GitHub, and `local:<branch>` for a local-only branch.

2. Claimed issues: list every issue the PR claims to address — fixes/closes/resolves references in the body plus anything its commits point to.
   - Read each issue in full, comments included, until you can state why the pre-PR code fails and what a correct fix must change.
   - For each, confirm the diff fixes the root cause and every condition the issue reports, not just the example given. Where feasible, verify with a check that fails on the base and passes on the PR.
   - An unfixed or partially fixed claimed issue is a blocking finding.

3. Design: judge the change as part of the codebase it lands in. Right layer and module; consistent with neighboring patterns and naming; no new API, dependency, or abstraction the codebase doesn't need. If a simpler design fits, suggest it with reasons.

4. Safety and correctness — verify in the code, never take the PR description's word:
   - failure paths: errors surfaced, resources released, nothing silently swallowed
   - edge cases: empty/zero/nil, boundaries, off-by-one, overflow, input encodings
   - concurrency: shared state, ordering, partial failure
   - external input: injection, path traversal, auth and privilege boundaries
   - existing callers and stored data: behavior changes, migrations, compatibility
   - tests: for a bug fix they fail on the base; they cover the failure mode, not only the happy path

5. Duplication: for each new function, search the codebase for an existing equivalent before accepting it.
   - Search by the operation's name and synonyms, by inputs and outputs, and by what its callers needed; also compare within the PR itself.
   - If an existing function fits, or generalizes to fit, the finding is to reuse or extend it instead of rewriting.

6. Above the form, show a compact fenced monospace overview with the reviewed short head ID and numbered findings. Put blockers (unfixed claim, correctness, safety) above suggestions (design, duplication, tests). Give each finding a `file:line`, the issue, and the smallest concrete fix.

7. Group outstanding choices in one native form (on OpenCode, one `question` call with a single `questions` array, native custom answers and Submit). Without forms, ask together in one chat message. Skip explicit answers and inapplicable choices; dismissal cancels posting.
   - **Findings** — Include all or select by number.
   - **Verdict** — ACK when no blockers remain; NACK when any blocker remains. Omitting a blocker from publication does not clear it.
   - **Publish** — Chat only or post one GitHub review.
8. If posting was explicitly selected, follow [the posting procedure](references/posting.md) for one inline review pinned to the reviewed commit. If the head changed, stop and refresh the review and approval. Report the verdict and the review URL if posted.
