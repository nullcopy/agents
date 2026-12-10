# Changelog audit

Read before editing release entries or rendering a historical release's tag message.

## Establish the net change

- Record the published baseline version, its archive's source SHA, and the candidate release SHA.
  For maintenance releases, use the last publication on that series, even if `main` has newer versions.
  Treat commit subjects and tags as discovery aids, not proof of what was published.
- Inspect the complete crate diff and changes to inherited workspace dependencies/features/MSRV:
  ```sh
  git log --oneline <baseline>..<release> -- <crate-path>
  git diff <baseline>..<release> -- <crate-path> Cargo.toml Cargo.lock rust-toolchain.toml
  cargo semver-checks check-release -p <crate> --baseline-rev <baseline> --all-features
  ```
- Use a compatible current toolchain for semver checks when the repository pins an older MSRV.
  A bumped breaking version can cause the tool to skip all compatibility checks; a clean result
  does not enumerate API changes or establish changelog completeness.
  Check suspected reexport/visibility false positives against actual public paths and source.
- Sweep public types, methods, fields, traits, impls, reexports, features, and multiline signatures.
  Inspect bodies and docs for behavior-only changes: validation, equality/ordering, configurable
  values, and privacy/security/cost guarantees. Do not limit the audit to lines containing `pub`.

## Reconcile entries

- Describe the net change consumers receive, not intermediate APIs or unreleased version migrations.
  Use final, actually existing public symbols; remove added-then-removed churn and consolidate duplicates.
- Cover observable bug fixes and semantic changes even without a signature change.
  Record dependency migrations when public types require consumers to migrate in lockstep.
- For a new crate, use one “Initial release” entry instead of an inventory of its API.
- Use `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, and applicable repository categories.
  Put breaking migrations in `Changed`, not a separate “Breaking changes” section.
  Lead `Changed` with `Migrated to <dependency> <version>` entries where appropriate.
- Name the public item and change. Explain adaptation only when it is not compiler-obvious.
  Omit argument positions, obvious compile errors, implementation detail, internal vocabulary,
  branch topology, skipped versions, rationale, and commit-by-commit history.
  Keep behavior details in rustdoc unless consumers need them to adapt.
- Keep `## [Unreleased]` at the top, empty after promotion.
  Preserve published sections except corrections to statements that were inaccurate when written.
  A later reexport or behavior change belongs to the new release, not an old published section.
- Compare dated sections against historical release content when a rebase/forward merge may have
  placed newer entries beneath an old heading. Check dependency version claims against the published
  source and lockfile; account for legitimate corrections rather than blindly restoring old text.
- Edit the repository's changelog sources, then regenerate and validate outputs. Keep new API/behavior
  entries with their functional changes; keep release consolidation with that crate's release commit.
  Never edit/delete already merged fragments to eliminate churn; consolidate in the release section.
- When only backfilling a tag, report inaccurate/missing entries for correction rather than silently
  rewriting historical release content. Use the reviewed corrected record for the message.
