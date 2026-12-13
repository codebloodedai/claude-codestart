#!/usr/bin/env bash
# build-pulse.sh: build PULSE.md, a Markdown snapshot of "today" that Claude Code
# loads at session start through a SessionStart hook.
#
# Usage:
#   build-pulse.sh            write PULSE.md
#   build-pulse.sh --print    write PULSE.md and print it (use this in the hook)
#
# Every section is optional and only appears when its source exists. Configure it
# with KEY=VALUE lines in $CODESTART_HOME/config.env (see examples/starter/), or
# with environment variables of the same name. Requires bash; git and gh are used
# when present. MIT licensed. https://github.com/codebloodedai/claude-codestart

set -euo pipefail

CODESTART_HOME="${CODESTART_HOME:-$HOME/.claude-codestart}"

# Read config.env as plain KEY=VALUE data (never executed). Environment wins.
if [ -f "$CODESTART_HOME/config.env" ]; then
  while IFS='=' read -r key value || [ -n "$key" ]; do
    key="${key#"${key%%[![:space:]]*}"}"
    case "$key" in ''|\#*) continue ;; esac
    [[ "$key" =~ ^CODESTART_[A-Z_]+$ ]] || continue
    value="${value%$'\r'}"; value="${value#\"}"; value="${value%\"}"
    value="${value/#\~/$HOME}"
    [ -z "${!key:-}" ] && printf -v "$key" '%s' "$value"
  done < "$CODESTART_HOME/config.env"
fi

: "${CODESTART_OUT:=$CODESTART_HOME/PULSE.md}"
: "${CODESTART_IDENTITY:=$CODESTART_HOME/identity.md}"
: "${CODESTART_FOCUS:=$CODESTART_HOME/focus.md}"
: "${CODESTART_NOTES_DIR:=}"        # folder of daily notes named YYYY-MM-DD.md
: "${CODESTART_NOTES_RECENT:=2}"    # past notes to include besides today's
: "${CODESTART_REPOS:=}"            # repo paths separated by ';'
: "${CODESTART_GITHUB:=0}"          # 1 = include your open PRs and issues via gh
: "${CODESTART_KB_INDEX:=}"         # index/map file of your knowledge base
: "${CODESTART_MAX_BYTES:=102400}"  # soft cap, about 25k tokens

section_file() { # title, path
  [ -n "$2" ] && [ -f "$2" ] || return 0
  printf '## %s\n\n%s\n\n' "$1" "$(cat "$2")"
}

TODAY=$(date +%Y-%m-%d)
mkdir -p "$(dirname "$CODESTART_OUT")"
TMP="$CODESTART_OUT.tmp"

{
  printf '# Pulse: %s\n\n' "$(date '+%A %Y-%m-%d %H:%M %Z')"
  printf '_Current state, rebuilt at session start. Trust it over older context for anything time-sensitive._\n\n'

  section_file "Who I am" "$CODESTART_IDENTITY"
  section_file "Current focus" "$CODESTART_FOCUS"

  if [ -n "$CODESTART_NOTES_DIR" ] && [ -d "$CODESTART_NOTES_DIR" ]; then
    section_file "Today's note ($TODAY)" "$CODESTART_NOTES_DIR/$TODAY.md"
    find "$CODESTART_NOTES_DIR" -maxdepth 1 -name '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md' \
      ! -name "$TODAY.md" -print 2>/dev/null | sort -r | head -n "$CODESTART_NOTES_RECENT" |
      while IFS= read -r f; do section_file "Note $(basename "$f" .md)" "$f"; done || true
  fi

  if [ -n "$CODESTART_REPOS" ] && command -v git >/dev/null 2>&1; then
    printf '## Repos\n\n'
    IFS=';' read -r -a repos <<< "$CODESTART_REPOS"
    for r in "${repos[@]}"; do
      r="${r/#\~/$HOME}"
      [ -n "$r" ] || continue
      if git -C "$r" rev-parse --git-dir >/dev/null 2>&1; then
        printf -- '- **%s** on `%s`: %s uncommitted, last commit %s\n' \
          "$(basename "$r")" "$(git -C "$r" branch --show-current)" \
          "$(git -C "$r" status --porcelain | wc -l | tr -d ' ')" \
          "$(git -C "$r" log -1 --format='%h %s (%ar)' 2>/dev/null || echo none)"
      else
        printf -- '- %s: not a git repo\n' "$r"
      fi
    done
    printf '\n'
  fi

  if [ "$CODESTART_GITHUB" = "1" ] && command -v gh >/dev/null 2>&1; then
    printf '## GitHub\n\n'
    gh search prs --author @me --state open --limit 10 --json repository,title,url \
      --jq '.[] | "- PR \(.repository.nameWithOwner): [\(.title)](\(.url))"' 2>/dev/null || true
    gh search issues --assignee @me --state open --limit 10 --json repository,title,url \
      --jq '.[] | "- Issue \(.repository.nameWithOwner): [\(.title)](\(.url))"' 2>/dev/null || true
    printf '\n'
  fi

  section_file "Knowledge base map" "$CODESTART_KB_INDEX"
} > "$TMP"

SIZE=$(wc -c < "$TMP" | tr -d ' ')
if [ "$SIZE" -gt "$CODESTART_MAX_BYTES" ]; then
  printf '\n> Warning: pulse is %s bytes, over the %s-byte soft cap. Trim your sources.\n' \
    "$SIZE" "$CODESTART_MAX_BYTES" >> "$TMP"
fi
mv "$TMP" "$CODESTART_OUT"

if [ "${1:-}" = "--print" ]; then
  cat "$CODESTART_OUT"
elif [ -t 1 ]; then
  echo "Wrote $CODESTART_OUT ($SIZE bytes)"
fi
