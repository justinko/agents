#!/usr/bin/env bash
# Lists every dependency manifest and version pin in a repository, grouped by ecosystem.
#
# Usage: find_manifests.sh [repo-dir]
#
# Output: one line per file, tab-separated: ECOSYSTEM  PATH  NOTE
# NOTE is "maybe-frozen" for paths that look deliberately pinned (versioned template
# directories, fixtures, vendored copies). Check the repo's docs before deciding.
# For package.json, NOTE also names the package manager detected from the lockfile.
set -euo pipefail

cd "${1:-.}"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  files() { git ls-files --cached --others --exclude-standard; }
else
  files() {
    find . -type f \
      -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/vendor/bundle/*' \
      -not -path '*/tmp/*' -not -path '*/log/*' -not -path '*/.venv/*' -not -path '*/target/*' \
      | sed 's|^\./||'
  }
fi

classify() {
  local path="$1" base
  base="$(basename "$path")"
  case "$path" in
    .github/workflows/*.yml|.github/workflows/*.yaml|.github/actions/*/action.yml|.github/actions/*/action.yaml)
      echo "github-actions"; return ;;
    config/deploy*.yml|config/deploy*.yaml)
      echo "deploy"; return ;;
    config/importmap.rb)
      echo "importmap"; return ;;
  esac
  case "$base" in
    Gemfile|gems.rb|*.gemspec) echo "ruby" ;;
    package.json) echo "javascript" ;;
    go.mod) echo "go" ;;
    pyproject.toml|Pipfile|requirements*.txt|requirements*.in|setup.cfg) echo "python" ;;
    Cargo.toml) echo "rust" ;;
    mix.exs) echo "elixir" ;;
    pom.xml|build.gradle|build.gradle.kts|libs.versions.toml|gradle-wrapper.properties) echo "jvm" ;;
    *.csproj|*.fsproj|Directory.Packages.props|global.json) echo "dotnet" ;;
    composer.json) echo "php" ;;
    .ruby-version|.node-version|.nvmrc|.python-version|.go-version|.tool-versions|mise.toml|.mise.toml|rust-toolchain|rust-toolchain.toml)
      echo "runtime" ;;
    Dockerfile|Dockerfile.*|*.Dockerfile|Containerfile) echo "docker" ;;
    compose.yml|compose.yaml|docker-compose*.yml|docker-compose*.yaml) echo "docker-compose" ;;
    Brewfile) echo "brew" ;;
    devcontainer.json) echo "devcontainer" ;;
    renovate.json|.renovaterc|.renovaterc.json|dependabot.yml) echo "update-policy" ;;
    .npmrc|.yarnrc.yml|pnpm-workspace.yaml|bunfig.toml) echo "js-config" ;;
    *) echo "" ;;
  esac
}

maybe_frozen() {
  local path="$1"
  case "/$path" in
    */v[0-9]/*|*/v[0-9][0-9]/*|*/fixtures/*|*/testdata/*|*/examples/*|*/templates/*|*/starters/*|*/vendor/*)
      # vendor/javascript is importmap's live vendored code, not a frozen copy.
      case "$path" in vendor/javascript/*) return 1 ;; esac
      return 0 ;;
  esac
  return 1
}

js_manager() {
  local dir
  dir="$(dirname "$1")"
  if [ -f "$dir/pnpm-lock.yaml" ]; then echo "pnpm"
  elif [ -f "$dir/bun.lock" ] || [ -f "$dir/bun.lockb" ]; then echo "bun"
  elif [ -f "$dir/yarn.lock" ] && [ -f "$dir/.yarnrc.yml" ]; then echo "yarn-berry"
  elif [ -f "$dir/yarn.lock" ]; then echo "yarn-classic"
  elif [ -f "$dir/package-lock.json" ]; then echo "npm"
  else echo "no-lockfile"
  fi
}

files | sort | while IFS= read -r path; do
  [ -f "$path" ] || continue
  eco="$(classify "$path")"
  [ -n "$eco" ] || continue

  notes=()
  [ "$eco" = "javascript" ] && notes+=("$(js_manager "$path")")
  maybe_frozen "$path" && notes+=("maybe-frozen")

  printf '%s\t%s\t%s\n' "$eco" "$path" "${notes[*]:-}"
done | sort -t $'\t' -k1,1 -k2,2
