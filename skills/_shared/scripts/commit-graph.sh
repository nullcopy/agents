#!/bin/sh
set -eu

case "$#:${6-}" in
  5:) rebase_marker= ;;
  6:--rebase) rebase_marker='  ◀ REBASE ONTO' ;;
  *)
    printf 'Usage: %s <target-oid> <head-oid> <fork-oid> <target-label> <head-label> [--rebase]\n' "$0" >&2
    exit 2
    ;;
esac

target=$1
head=$2
fork=$3
target_label=$4
head_label=$5

graph=$(git log --graph --no-color --no-decorate --no-notes --no-show-signature \
  --abbrev=7 --format='%H %h %s' "$target" "$head" --not "$fork^@" --)

printf '%s\n' "$graph" | awk \
  -v target="$target" -v head="$head" -v fork="$fork" \
  -v target_label="$target_label" -v head_label="$head_label" \
  -v rebase_marker="$rebase_marker" '
  match($0, /[0-9a-f]+ /) {
    lane = substr($0, 1, RSTART - 1)
    commit = substr($0, RSTART, RLENGTH - 1)
    summary = substr($0, RSTART + RLENGTH)
    subject_start = index(summary, " ")
    short_id = substr(summary, 1, subject_start - 1)
    subject = substr(summary, subject_start + 1)

    labels = ""
    markers = ""
    if (commit == target) {
      labels = "target: " target_label
      markers = rebase_marker
    }
    if (commit == head)
      labels = labels (labels == "" ? "" : ", ") "head: " head_label
    if (commit == fork)
      markers = markers "  ◀ FORK POINT"

    printf "%s%s", lane, short_id
    if (labels != "") printf " (%s)", labels
    if (subject != "") printf " %s", subject
    print markers
    next
  }
  { print }
'
