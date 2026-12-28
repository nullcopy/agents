---
name: trigger-zallet-integration-tests
description: Trigger integration tests for a zcash/zallet fork PR through a disposable same-repository draft and clean it up once the downstream run starts.
---

1. Inspect the original PR in `zcash/zallet`: confirm it is open and fork-based, and identify its head and base. Use an authenticated `gh`, a Git checkout, and a GitHub SSH or HTTPS URL with write access to `zcash/zallet`. Qualify branches in previews and reports independently against their repositories: `<remote>/<branch>` for an unambiguous alias, `<owner>/<repo>:<branch>` if there is no unambiguous alias or on GitHub, and `local:<branch>` for a local-only branch. Use full IDs and raw refs in commands.
2. Use the default integration-tests revision unless the user requests a different `zcash/integration-tests` branch or SHA. If a custom revision is requested, check whether the original PR body can be edited before creating the draft: the dispatch workflow reads `ZIT-Revision: <ref>` from the first PR matching the SHA. With authorization, add or update that line on the original PR and pass the same revision to the script. If the original cannot be edited, explain that the draft's revision line might not be picked up and resolve whether to proceed. Group any outstanding decisions together; skip explicit answers and cancel on dismissal.
3. Resolve `<skill-dir>` from this `SKILL.md`. Start the trigger, passing the optional revision only if needed:
   ```sh
   "<skill-dir>/scripts/trigger.sh" start <original-pr> <zallet-url> [revision]
   ```
   The script verifies the exact fork head and opens a disposable draft on the original base. If the designated branch or a PR using it already exists, stop and inspect it separately. Do not reuse or automatically clean up pre-existing resources. On partial failure, report the created resources and inspect their state before retrying.
4. Use the draft URL and full pinned head printed by this invocation:
   ```sh
   "<skill-dir>/scripts/trigger.sh" follow <original-pr> <zallet-url> <draft-url> <pinned-head>
   ```
   This watches only the trigger job, then identifies a `CI` run titled `zallet-interop-request` by creation time around the successful dispatch step. The downstream SHA belongs to `zcash/integration-tests`; it does not identify the source PR. If no run is visible yet or it is queued, check again with `follow`, not `start`. For a missing trigger, check the path filters in `integration.yml`; docs, unrelated workflows, licensing, and supply-chain-only changes may be excluded. For ambiguous runs or an unverified head, preserve the draft and branch and report the blocker.
5. Once the downstream run starts, `follow` closes the draft and deletes only its verified branch. Report the downstream URL, status, and any cleanup blocker without waiting for completion. Never merge the draft or comment on either PR. For another revision, start a new attempt after cleanup.
