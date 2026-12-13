# claude-codestart

[![CI](https://github.com/codebloodedai/claude-codestart/actions/workflows/ci.yml/badge.svg)](https://github.com/codebloodedai/claude-codestart/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**End cold starts for Claude Code.** Every new session opens already knowing what you're working on today.

`CLAUDE.md` tells Claude who you are. It doesn't know what changed since yesterday: your current priorities, today's notes, which branches are dirty, which PRs are waiting on you. claude-codestart builds that into one Markdown file, `PULSE.md`, and a `SessionStart` hook loads it into every session before you type.

No database, no embeddings, no service. One script (Bash or PowerShell) and one hook.

## What it builds

```markdown
# Pulse: Monday 2026-12-14 09:02 CST

## Who I am
Backend developer on a small team. TypeScript and Postgres. Small PRs, tests first.

## Current focus
- [ ] Finish the rate-limiter PR and get it reviewed
- [ ] Fix the flaky login test in CI

## Today's note (2026-12-14)
- Standup: payments team needs the orders migration plan by Thursday

## Repos
- **my-app** on `feat/rate-limit`: 3 uncommitted, last commit a1b2c3d add token bucket (2 hours ago)

## GitHub
- PR acme/my-app: [Add rate limiting to public API](https://github.com/acme/my-app/pull/42)
```

Every section is optional and appears only when its source exists. Full sample: [examples/starter/sample-PULSE.md](examples/starter/sample-PULSE.md).

| Section | Source |
| --- | --- |
| Who I am | `~/.claude-codestart/identity.md` |
| Current focus | `~/.claude-codestart/focus.md` |
| Today's note + recent notes | a daily-notes folder (`YYYY-MM-DD.md`), e.g. Obsidian or Logseq |
| Repos | branch, uncommitted files and last commit for each repo you list |
| GitHub | your open PRs and assigned issues, via `gh` |
| Knowledge base map | an index file of your notes, so the agent knows where to look |

## Install

### macOS / Linux / WSL

```sh
git clone https://github.com/codebloodedai/claude-codestart.git
cd claude-codestart
mkdir -p ~/.claude-codestart
cp scripts/build-pulse.sh ~/.claude-codestart/
cp examples/starter/{identity.md,focus.md,config.env} ~/.claude-codestart/
~/.claude-codestart/build-pulse.sh --print     # check the output
```

Then merge [`hooks/session-start.example.json`](hooks/session-start.example.json) into `~/.claude/settings.json`.

### Windows (PowerShell)

```powershell
git clone https://github.com/codebloodedai/claude-codestart.git
cd claude-codestart
$dir = Join-Path $HOME '.claude-codestart'
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item scripts\build-pulse.ps1, examples\starter\identity.md, examples\starter\focus.md, examples\starter\config.env $dir
& "$dir\build-pulse.ps1" -Print                 # check the output
"powershell -NoProfile -ExecutionPolicy Bypass -File `"$dir\build-pulse.ps1`" -Print"   # your hook command
```

Put that last line's output in the `command` field of [`hooks/session-start.windows.example.json`](hooks/session-start.windows.example.json) and merge it into `%USERPROFILE%\.claude\settings.json`.

### Check it works

Edit `identity.md`, `focus.md` and `config.env`, then open a new terminal:

```sh
claude -p "No tool calls. What's my current focus?"
```

If it answers from your `focus.md`, you're done. More detail and troubleshooting: [docs/installation.md](docs/installation.md).

## Configure

`config.env` is plain `KEY=VALUE` lines, read as data and never executed. Both scripts read the same file. Environment variables with the same names override it.

| Key | Default | What it does |
| --- | --- | --- |
| `CODESTART_NOTES_DIR` | off | Folder of daily notes named `YYYY-MM-DD.md` |
| `CODESTART_NOTES_RECENT` | `2` | Past notes to include besides today's |
| `CODESTART_REPOS` | off | Repo paths separated by `;` |
| `CODESTART_GITHUB` | `0` | `1` lists your open PRs and assigned issues (needs `gh`) |
| `CODESTART_KB_INDEX` | off | Index or map file of your knowledge base |
| `CODESTART_MAX_BYTES` | `102400` | Soft size cap (about 25k tokens); adds a warning when exceeded |
| `CODESTART_HOME` | `~/.claude-codestart` | Where the files live (set as an environment variable) |

Need something else in the pulse? The scripts are short. Copy one and add a section.

## How it fits

`CLAUDE.md` holds what rarely changes. The pulse holds today. Everything else stays on disk for the agent to read when it needs it. Keep the pulse small: it costs context in every session. Why it's built this way: [docs/architecture.md](docs/architecture.md).

## Status

🟢 Active. v0.1.0. Issues and PRs welcome; see the [contribution guide](https://github.com/codebloodedai/.github/blob/main/CONTRIBUTING.md).

## License

MIT. Part of [CodeBloodedAI](https://github.com/codebloodedai). Inspired by Andrej Karpathy's [LLM-maintained wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).
