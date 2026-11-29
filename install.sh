#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src_dir="$repo_root/skills"
claude_dir="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
codex_dir="${CODEX_SKILLS_DIR:-$HOME/.agents/skills}"

if [ ! -d "$src_dir" ]; then
  echo "no skills directory at $src_dir" >&2
  exit 1
fi

status=0

install_skills() {
  local dest_dir="$1" skill target name link current
  if ! mkdir -p "$dest_dir"; then
    status=1
    return
  fi

  for skill in "$src_dir"/*/; do
    [ -f "${skill}SKILL.md" ] || continue
    target="${skill%/}"
    name="${target##*/}"
    link="$dest_dir/$name"

    if [[ "$link" -ef "$target" ]]; then
      echo "ok       $link"
      continue
    fi
    if [ -L "$link" ]; then
      current="$(readlink "$link")"
      case "$current" in
        "$repo_root"/*) ;;
        *)
          echo "skipped  $link (points to $current)" >&2
          status=1
          continue
          ;;
      esac
    elif [ -e "$link" ]; then
      echo "skipped  $link (already exists)" >&2
      status=1
      continue
    fi

    if ln -sfn "$target" "$link"; then
      echo "linked   $link"
    else
      status=1
    fi
  done
}

new_claude_dir=false
[ -d "$claude_dir" ] || new_claude_dir=true
install_skills "$codex_dir"
install_skills "$claude_dir"
if [ "$new_claude_dir" = true ] && [ -d "$claude_dir" ]; then
  echo "Created $claude_dir. Restart Claude Code so it picks up the new directory."
fi

exit "$status"
