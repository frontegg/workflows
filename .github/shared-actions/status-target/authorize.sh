#!/usr/bin/env bash
set -euo pipefail

readonly TRUSTED_DISPATCHER='frontegg-bot[bot]'
readonly ALLOWED_REPOSITORIES_FILE="$(dirname "${BASH_SOURCE[0]}")/allowed-repositories"
output_file="${GITHUB_OUTPUT:-/dev/stdout}"

if [[ ! "${DISPATCH_ID:-}" =~ ^([A-Za-z0-9_.-]+)/([0-9a-f]{40})$ ]]; then
  echo "::error::dispatch_id must be <repository>/<full 40-character commit sha>"
  exit 1
fi
repository="${BASH_REMATCH[1]}"
commit_sha="${BASH_REMATCH[2]}"
full_repository="${STATUS_OWNER:-}/${repository}"

if ! grep -qixF -- "$full_repository" "$ALLOWED_REPOSITORIES_FILE"; then
  echo "::error::${full_repository} is not an allowed commit status target"
  exit 1
fi

if [[ "${RUN_ACTOR:-}" != "$TRUSTED_DISPATCHER" ]]; then
  echo "::warning::Skipping commit status for ${full_repository}: run was not dispatched by ${TRUSTED_DISPATCHER}"
  echo "authorized=false" >> "$output_file"
  exit 0
fi

{
  echo "authorized=true"
  echo "repository=${repository}"
  echo "sha=${commit_sha}"
} >> "$output_file"
