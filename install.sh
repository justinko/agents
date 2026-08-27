#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src_dir="$repo_root/skills"
dest_dir="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

if [ ! -d "$src_dir" ]; then
  echo "no skills directory at $src_dir" >&2
  exit 1
fi

created_dest=false
if [ ! -d "$dest_dir" ]; then
  mkdir -p "$dest_dir"
  created_dest=true
fi

status=0

for skill in "$src_dir"/*/; do
  [ -d "$skill" ] || continue

  target="${skill%/}"
  name="$(basename "$target")"
  link="$dest_dir/$name"

  if [ -L "$link" ]; then
    current="$(readlink "$link")"
    if [ "$current" = "$target" ]; then
      echo "ok       $name"
      continue
    fi
    case "$current" in
      "$repo_root"/*) ;;
      *)
        echo "skipped  $name (symlink to $current, not this repo)" >&2
        status=1
        continue
        ;;
    esac
  elif [ -e "$link" ]; then
    echo "skipped  $name ($link already exists and is not a symlink)" >&2
    status=1
    continue
  fi

  ln -sfn "$target" "$link"
  echo "linked   $name"
done

if [ "$created_dest" = true ]; then
  echo
  echo "Created $dest_dir. Restart Claude Code so it picks up the new directory."
fi

exit "$status"
