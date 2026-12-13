#!/usr/bin/env bats
# Tests for scripts/build-pulse.sh. Each test runs in a throwaway HOME.

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/../scripts/build-pulse.sh"
  export HOME="$BATS_TEST_TMPDIR/home"
  export CODESTART_HOME="$HOME/.claude-codestart"
  mkdir -p "$CODESTART_HOME"
  TODAY=$(date +%Y-%m-%d)
}

@test "builds a pulse with only a header when nothing is configured" {
  run bash "$SCRIPT" --print
  [ "$status" -eq 0 ]
  [[ "$output" == "# Pulse: "* ]]
  [[ "$output" != *"## Who I am"* ]]
  [ -f "$CODESTART_HOME/PULSE.md" ]
}

@test "includes identity and focus files" {
  echo "Test identity line" > "$CODESTART_HOME/identity.md"
  echo "- [ ] Test focus item" > "$CODESTART_HOME/focus.md"
  run bash "$SCRIPT" --print
  [ "$status" -eq 0 ]
  [[ "$output" == *"## Who I am"*"Test identity line"* ]]
  [[ "$output" == *"## Current focus"*"Test focus item"* ]]
}

@test "includes today's note and the most recent past notes only" {
  notes="$HOME/notes"; mkdir -p "$notes"
  echo "today entry" > "$notes/$TODAY.md"
  echo "newer entry" > "$notes/2000-01-03.md"
  echo "older entry" > "$notes/2000-01-02.md"
  echo "ignored" > "$notes/not-a-date.md"
  printf 'CODESTART_NOTES_DIR=%s\nCODESTART_NOTES_RECENT=1\n' "$notes" > "$CODESTART_HOME/config.env"
  run bash "$SCRIPT" --print
  [ "$status" -eq 0 ]
  [[ "$output" == *"today entry"* ]]
  [[ "$output" == *"newer entry"* ]]
  [[ "$output" != *"older entry"* ]]
  [[ "$output" != *"ignored"* ]]
}

@test "summarizes repos and flags paths that are not repos" {
  repo="$HOME/src/demo"; mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "first commit"
  touch "$repo/dirty.txt"
  printf 'CODESTART_REPOS=%s;%s/src/missing\n' "$repo" "$HOME" > "$CODESTART_HOME/config.env"
  run bash "$SCRIPT" --print
  [ "$status" -eq 0 ]
  [[ "$output" == *"**demo**"*"1 uncommitted"*"first commit"* ]]
  [[ "$output" == *"missing: not a git repo"* ]]
}

@test "config.env is read as data, never executed" {
  printf 'CODESTART_FOCUS=$(touch %s/pwned)\nrm -rf /tmp/should-not-run\n' "$HOME" > "$CODESTART_HOME/config.env"
  run bash "$SCRIPT"
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/pwned" ]
}

@test "environment variables override config.env" {
  echo "from config" > "$HOME/a.md"; echo "from env" > "$HOME/b.md"
  printf 'CODESTART_FOCUS=%s/a.md\n' "$HOME" > "$CODESTART_HOME/config.env"
  CODESTART_FOCUS="$HOME/b.md" run bash "$SCRIPT" --print
  [[ "$output" == *"from env"* ]]
  [[ "$output" != *"from config"* ]]
}

@test "warns when the pulse is over the size cap" {
  head -c 3000 /dev/zero | tr '\0' 'x' > "$CODESTART_HOME/focus.md"
  CODESTART_MAX_BYTES=1000 run bash "$SCRIPT" --print
  [[ "$output" == *"over the 1000-byte soft cap"* ]]
}
