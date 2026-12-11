#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

REF="${HUGO_MODULE_REF:-${1:-develop}}"

require_command() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
}

require_command hugo
require_command go
require_command rg
require_command perl

if [[ ! -f hugo.yaml ]]; then
  echo "hugo.yaml not found in $ROOT_DIR" >&2
  exit 1
fi

pin_module_version() {
  local module="$1"
  local version="$2"
  perl -0777 -i -pe "s{(^\\s*-\\s+path:\\s+\\Q${module}\\E\\s*\\n\\s*version:\\s*).*\$}{\\1${version}}mg" hugo.yaml
}

mapfile -t modules < <(
  rg --no-filename -o 'external/[^/"]+' content \
    | sed 's#^external/#github.com/ibiscum/#' \
    | sort -u
)

if [[ ${#modules[@]} -eq 0 ]]; then
  echo "No include modules found under content/."
  exit 0
fi

echo "Updating include modules to ref: $REF"

for module in "${modules[@]}"; do
  if ! rg -q "path: ${module}" hugo.yaml; then
    echo "Skipping ${module}: no matching import in hugo.yaml"
    continue
  fi

  echo "-> hugo mod get ${module}@${REF}"
  if ! hugo mod get "${module}@${REF}"; then
    echo "Failed to resolve ${module}@${REF}" >&2
    exit 1
  fi

  version="$(go list -m -f '{{.Version}}' "${module}")"
  pin_module_version "$module" "$version"
  echo "   pinned ${module} => ${version}"
done

echo "Running hugo mod tidy..."
hugo mod tidy

echo "Building site to refresh rendered includes..."
hugo --gc --minify

echo "Done. Updated files:"
git --no-pager status --short -- hugo.yaml go.mod go.sum hugo.direct.sum public || true
