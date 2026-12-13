# Installation

About five minutes on macOS, Linux, WSL or Windows.

## Requirements

- Claude Code (`claude --version`)
- macOS / Linux / WSL: `bash`
- Windows: Windows PowerShell 5.1 (built in) or PowerShell 7
- Optional: `git` for the Repos section, [`gh`](https://cli.github.com/) (logged in) for the GitHub section

## 1. Copy the files

Your files live in `~/.claude-codestart` (Windows: `%USERPROFILE%\.claude-codestart`), separate from the repo, so updating the repo never touches your data.

### macOS / Linux / WSL

```sh
git clone https://github.com/codebloodedai/claude-codestart.git
cd claude-codestart
mkdir -p ~/.claude-codestart
cp scripts/build-pulse.sh ~/.claude-codestart/
cp examples/starter/{identity.md,focus.md,config.env} ~/.claude-codestart/
```

### Windows

```powershell
git clone https://github.com/codebloodedai/claude-codestart.git
cd claude-codestart
$dir = Join-Path $HOME '.claude-codestart'
New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item scripts\build-pulse.ps1, examples\starter\identity.md, examples\starter\focus.md, examples\starter\config.env $dir
```

## 2. Fill in your files

- `identity.md`: two or three lines about you that apply to every session.
- `focus.md`: your current priorities. Update it as they change.
- `config.env`: point it at your daily notes, repos and knowledge-base index. Delete lines you don't use; anything missing is skipped.

## 3. Check the output

```sh
~/.claude-codestart/build-pulse.sh --print
```

```powershell
& "$HOME\.claude-codestart\build-pulse.ps1" -Print
```

You should see a `# Pulse:` header followed by your sections.

## 4. Add the hook

Open `~/.claude/settings.json` (create it with `{}` if it doesn't exist) and merge in the `hooks` block from:

- macOS / Linux / WSL: [`hooks/session-start.example.json`](../hooks/session-start.example.json)
- Windows: [`hooks/session-start.windows.example.json`](../hooks/session-start.windows.example.json), with `YOUR-USERNAME` replaced. This prints your exact command:

  ```powershell
  "powershell -NoProfile -ExecutionPolicy Bypass -File `"$HOME\.claude-codestart\build-pulse.ps1`" -Print"
  ```

If you already have a `hooks` key, add the `SessionStart` entry to it. Don't replace settings you rely on.

## 5. Verify

Open a new terminal:

```sh
claude -p "No tool calls. What's my current focus?"
```

It should answer from your `focus.md`.

## Troubleshooting

**Nothing loads.** Check that `settings.json` is valid JSON (`jq . ~/.claude/settings.json`, or paste it into any JSON validator). One stray comma disables every hook.

**The hook runs but the pulse is empty or wrong.** Run the script by hand (step 3) and read any error it prints.

**Changes don't show up.** The pulse is built when a session starts. Start a new session, or run `/clear`.

**Windows: "running scripts is disabled".** The hook command includes `-ExecutionPolicy Bypass` for that reason. When running by hand, use the same flag or `Unblock-File` on the script.

**The pulse is too big.** Lower `CODESTART_NOTES_RECENT`, trim `focus.md`, or point `CODESTART_KB_INDEX` at a shorter index. The script adds a warning past `CODESTART_MAX_BYTES`.

## Upgrading from 0.0.1

0.0.1 shipped a template you edited directly. 0.1.0 reads your content from `identity.md`, `focus.md` and `config.env` instead:

1. Move your identity text into `identity.md` and your priorities into `focus.md`.
2. Put your journal folder in `CODESTART_NOTES_DIR` and your todo file in `CODESTART_FOCUS`.
3. Copy the new `build-pulse.sh` over the old one. The old hook command still works; `--print` is shorter.

## Uninstall

Remove the `SessionStart` block from `settings.json` and delete `~/.claude-codestart`. Nothing else is installed.
