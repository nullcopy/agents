#!/bin/sh
set -eu

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

usage() {
  printf 'Usage: %s start <original-pr> <zallet-url> [revision]\n' "$0" >&2
  printf '       %s follow <original-pr> <zallet-url> <draft-url> <pinned-head>\n' "$0" >&2
  exit 2
}

case "$#:${1-}" in
  3:start|4:start|5:follow) ;;
  *) usage ;;
esac

zallet=zcash/zallet
integration=zcash/integration-tests
pr=$2
remote=$3
case "$pr" in ''|*[!0-9]*) usage ;; esac
case "$remote" in
  https://github.com/zcash/zallet|https://github.com/zcash/zallet.git|\
  git@github.com:zcash/zallet|git@github.com:zcash/zallet.git|\
  ssh://git@github.com/zcash/zallet|ssh://git@github.com/zcash/zallet.git) ;;
  *) die "Use a GitHub HTTPS or SSH URL for $zallet." ;;
esac
branch=trigger-integration-tests-$pr
ref=refs/heads/$branch
label=$zallet:$branch
tab=$(printf '\t')

start() {
  revision=$1
  case "$revision" in
    *'
'*) die 'ZIT-Revision must be a single line.' ;;
  esac

  original=$(gh pr view "$pr" --repo "$zallet" \
    --json state,isCrossRepository,headRefOid,baseRefName \
    --jq 'select(.state == "OPEN" and .isCrossRepository) | [.headRefOid, .baseRefName] | @tsv')
  [ -n "$original" ] || die 'The original PR must be open and fork-based.'
  IFS="$tab" read -r head base <<EOF
$original
EOF
  git fetch --no-tags "$remote" "refs/pull/$pr/head"
  [ "$(git rev-parse FETCH_HEAD)" = "$head" ] || die 'Fetched PR head does not match GitHub metadata.'

  existing=$(gh pr list --repo "$zallet" --head "$branch" --state open --json number --jq 'length')
  [ "$existing" = 0 ] || die "An open PR already uses $label; review it separately."
  existing_ref=$(git ls-remote --refs "$remote" "$ref")
  [ -z "$existing_ref" ] || die "The existing branch $label was preserved."
  # An empty expected value requires the remote ref to be absent.
  pushed=$(git push --porcelain --force-with-lease="$ref:" "$remote" "$head:$ref") ||
    die "Could not create $label; any pre-existing branch is preserved."
  # Git can report an up-to-date ref as success without checking the lease.
  printf '%s\n' "$pushed" | grep -q "^[*]$tab" ||
    die "Git did not create $label; review the branch separately."
  printf 'Created %s\n' "$label"

  body="DO NOT MERGE!
This draft only triggers integration tests for #$pr, whose fork cannot access the dispatch secrets."
  if [ -n "$revision" ]; then
    body="$body

ZIT-Revision: $revision"
  fi
  draft=$(gh pr create --repo "$zallet" --draft --base "$base" --head "$branch" \
    --title "DNM! integration test trigger PR for #$pr" --body "$body") ||
    die "Draft creation failed; check $label and GitHub before retrying."
  printf 'Draft: %s\nPinned head: %s\n' "$draft" "$head"
  verify_draft
}

verify_draft() {
  metadata=$(gh pr view "$draft" --repo "$zallet" --json state,isDraft,headRepository,headRefName,headRefOid,createdAt \
    --jq 'select(.state == "OPEN" and .isDraft and .headRepository.nameWithOwner == "zcash/zallet") |
          [.headRefName, .headRefOid, .createdAt] | @tsv')
  [ -n "$metadata" ] || die 'Expected an open same-repository draft PR created by this run.'
  IFS="$tab" read -r draft_branch draft_head draft_created <<EOF
$metadata
EOF
  [ "$draft_branch" = "$branch" ] && [ "$draft_head" = "$head" ] ||
    die "Draft no longer matches the pinned head and $label."
}

follow() {
  draft_number=${draft##*/}
  case "$draft_number" in ''|*[!0-9]*) usage ;; esac
  [ "$draft" = "https://github.com/$zallet/pull/$draft_number" ] || usage
  verify_draft

  trigger=$(gh run list --repo "$zallet" --workflow integration.yml --event pull_request \
    --branch "$branch" --commit "$head" --created ">=$draft_created" --json databaseId --jq '.[].databaseId')
  case "$trigger" in
    '') die 'No matching trigger run yet; check timing and workflow path filters.' ;;
    *[!0-9]*) die 'Multiple matching trigger runs; the draft and branch were preserved.' ;;
  esac
  gh run watch "$trigger" --repo "$zallet" --exit-status

  # The downstream run is created during dispatch or within seconds afterward.
  window=$(gh run view "$trigger" --repo "$zallet" --json jobs \
    --jq '.jobs[].steps[] | select(.name == "Trigger integration tests" and .conclusion == "success") |
          .startedAt + ".." + (.completedAt | fromdateiso8601 + 60 | todateiso8601)')
  case "$window" in
    *'
'*|'') die 'No unique successful dispatch step; the draft and branch were preserved.' ;;
  esac
  run=$(gh run list --repo "$integration" --event repository_dispatch --created "$window" --limit 100 \
    --json databaseId,name,displayTitle \
    --jq 'if length == 100 then error("Too many dispatches to identify the run") else
          .[] | select(.name == "CI" and .displayTitle == "zallet-interop-request") | .databaseId end')
  case "$run" in
    '') die 'No downstream run found yet; the draft and branch were preserved.' ;;
    *[!0-9]*) die 'Multiple downstream candidates; the draft and branch were preserved.' ;;
  esac
  result=$(gh run view "$run" --repo "$integration" --json status,url --jq '[.status, .url] | @tsv')
  IFS="$tab" read -r status url <<EOF
$result
EOF
  printf 'Integration run: %s (%s)\n' "$url" "$status"
  case "$status" in
    in_progress) ;;
    completed)
      # A fast run may finish before it is observed in progress. Exclude runs skipped before execution.
      executed=$(gh run view "$run" --repo "$integration" --json jobs \
        --jq '[.jobs[].steps[] | select(.conclusion == "success" or .conclusion == "failure")] | length')
      [ "$executed" -gt 0 ] || return 0
      ;;
    *) return 0 ;;
  esac

  verify_draft
  published=$(git ls-remote --refs "$remote" "$ref")
  [ "$published" = "$head$tab$ref" ] || die "The remote head of $label changed; cleanup stopped."
  gh pr close "$draft" --repo "$zallet"
  git push --force-with-lease="$ref:$head" "$remote" ":$ref" ||
    die "The draft was closed, but $label could not be deleted."
  printf 'Closed %s and deleted %s\n' "$draft" "$label"
}

case "$1" in
  start) start "${4-}" ;;
  follow)
    draft=$4
    head=$5
    follow
    ;;
esac
