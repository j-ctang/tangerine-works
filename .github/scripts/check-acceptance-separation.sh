#!/usr/bin/env bash
# Fail when one change touches acceptance checks and other files.
# Reads changed paths, one per line, on stdin. Include old paths of renames.
set -euo pipefail

is_check() {
  case "$1" in
    acceptance/*) return 0 ;;
    .github/scripts/check-acceptance-separation.sh) return 0 ;;
    .github/workflows/acceptance-separation.yml) return 0 ;;
    .github/workflows/pr-evidence.yml) return 0 ;;
    .github/scripts/check-pr-evidence.sh) return 0 ;;
    .github/scripts/test-check-pr-evidence.sh) return 0 ;;
    *) return 1 ;;
  esac
}

checks=()
other=()
while IFS= read -r path || [ -n "$path" ]; do
  [ -z "$path" ] && continue
  if is_check "$path"; then
    checks+=("$path")
  else
    other+=("$path")
  fi
done

if [ "$((${#checks[@]} + ${#other[@]}))" -eq 0 ]; then
  echo "::error::No changed paths read. The guard cannot verify this change."
  exit 1
fi

if [ "${#checks[@]}" -gt 0 ] && [ "${#other[@]}" -gt 0 ]; then
  echo "::error::Acceptance checks changed with other files. Split them into separate PRs."
  echo "Acceptance checks:"
  printf '  %s\n' "${checks[@]}"
  echo "Other files:"
  printf '  %s\n' "${other[@]}"
  exit 1
fi

echo "OK: ${#checks[@]} acceptance check file(s), ${#other[@]} other file(s)."
