# librustzcash

Read for releases in https://github.com/zcash/librustzcash.
Read the selected branch's maintained `.agents/skills/librustzcash-release/SKILL.md` and its overlay,
`AGENTS.md`, `CONTRIBUTING.md`, `.changes/README.md`, and release CI before applying these details.
Use repository-local mechanics rather than maintaining a second copy of that skill.
Keep the parent skill's final-revision approval gate even if local instructions put tags before review.

## Scope and dependencies

- Confirm the base; maintenance branches conventionally use `maint/<crate>-<x.y>.x`.
  Resolve published baselines from crate archives, not commit subjects or the highest tag.
- Confirm the actual dependency graph; this conventional bottom-up order is only a starting point:
  `zcash_encoding` / `equihash` / `f4jumble` → `zcash_protocol` →
  `zcash_address` / `zip321` → `zcash_transparent` → `zcash_primitives` →
  `zcash_proofs` → `zcash_keys` → `pczt` → `zcash_client_backend` →
  `zcash_pool_migration` → `zcash_client_sqlite`.
  Do not release every crate automatically. Confirm any required `orchard`, `sapling-crypto`,
  or `zcash_script` release is available before publishing dependents.
- Check the repository's contribution gate and disclosure rules before opening a PR.
  Treat functional changes in a release PR as explicit review scope, not incidental bump edits.

## Generated changelogs and verification

For crates in `.changes/projects.toml`, edit `.changes/releases/<crate>/<version>.md`, not generated
`CHANGELOG.md`. Run the repository's tools:

```sh
scripts/changelog.py draft <crate> <version> --write
# Audit/edit the generated release section against the published baseline.
scripts/changelog.py assemble
scripts/changelog.py check
```

- Check the draft's predecessor against the actual published baseline: its automatic selection is tag-based.
  If tags are missing or misleading, use the tool's documented `--since` override with a verified tag;
  stop and resolve baseline provenance rather than trusting an incomplete draft.
- Consolidate superseded prerelease sections as documented by the local tool, preserving the record
  of published releases except approved corrections. Do not delete published sections casually.
- Never edit, move, or delete already merged `.changes/log/` fragments.
  Add a new dependent fragment for a migration:
  ```sh
  scripts/changelog.py new <dependent> Changed -m 'Migrated to `<crate> <version>`.'
  ```
  Reassemble/check after adding fragments; hand-audit combined entries in the dependent's release section.
- Run `cargo check --workspace --tests --all-features`, relevant tests, `cargo vet`, and
  `cargo vet prune`; inspect each exit status and include `Cargo.lock` and
  `supply-chain/imports.lock` in the appropriate crate's release commit.
  Use `cargo +stable semver-checks` when the pinned MSRV cannot run semver checks.
  Follow local formatting policy without sweeping unrelated files.

## Approval, tags, CI, publication

1. Open the release PR, finish review edits, and get approving human review of its final head.
   Follow repository requirements and explicit maintainer agreements about who may approve;
   do not require an additional reviewer by default.
2. After verifying approval, create signed `<crate>-<version>` tags on the verified release commits,
   using each crate's full audited changelog section.
   Verify and push named tags to the canonical repository. Keep the approved branch unchanged.
3. Require upstream tags before merge: `.github/helpers/check-release-tags.py` checks bumped versions
   and is a dependency of the aggregated required checks.
   A tag push alone does not restart PR CI: `ci.yml`'s push trigger targets `main`, not tags.
   Find the failed PR run for the approved SHA, then rerun it:
   ```sh
   gh run rerun <run-id> --repo zcash/librustzcash --failed
   ```
   Wait for all required checks, including aggregation and any subsequent checks, to be green.
   Do not add a dummy commit or rebase to trigger CI.
4. Hand publication to an authorized crates.io publisher from a clean checkout of the approved
   release branch, after separate explicit human authorization. The repository has no crate-publishing
   GitHub Action; do not assume pushing tags publishes anything.
   Publish bottom-up and wait for each prerequisite's registry availability.
5. After successful publication, merge with a merge commit; never squash or rebase the release commits.

## Downstream evidence

Read the exact release PR and motivation, then agree verification scope. Zebra verification is
release-specific, not a universal requirement for Zcash crates.
When requested, pre-publication exact-source verification may require replacing downstream git
patches with paths to the approved source and raising requirements to exact prerelease versions,
including external crates such as `zcash_script`. Record the revisions, patches, feature set,
commands, and results. Do not describe this as a registry-only build.
Only claim registry-only verification after publication when the build actually resolves the
published versions without local/git overrides.
