#!/usr/bin/env bash
set -u

case "${1:-}" in
  commit|push|pull) action=$1 ;;
  *) echo "Usage: bash submodules.sh {commit|push|pull} [commit message]" >&2; exit 2 ;;
esac

cd "$(dirname "$0")" || exit 1
message=${2:-"chore: update submodule"}
failed=0

for repo in rotation-monitor earl-etf-dashboard national-team-etf-flow dividend-dashboard; do
  echo "=== $repo: $action ==="
  if [[ ! -e "$repo/.git" ]]; then
    echo "Missing Git repository: $repo" >&2
    failed=1
    continue
  fi
  branch=$(git -C "$repo" branch --show-current) || { failed=1; continue; }
  if [[ "$branch" != dev ]]; then
    echo "Expected dev branch, found: ${branch:-detached HEAD}" >&2
    failed=1
    continue
  fi
  case "$action" in
    commit)
      if ! git -C "$repo" add -A; then failed=1; continue; fi
      git -C "$repo" diff --cached --quiet
      result=$?
      if [[ $result -eq 0 ]]; then
        echo "No changes to commit"
      elif [[ $result -eq 1 ]]; then
        git -C "$repo" commit -m "$message" || failed=1
      else
        failed=1
      fi
      ;;
    push) git -C "$repo" push -u origin HEAD:dev || failed=1 ;;
    pull) git -C "$repo" pull --ff-only origin dev || failed=1 ;;
  esac
done
exit "$failed"
