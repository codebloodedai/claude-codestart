# Starter example

A working setup: who you are, what you're focused on, today's daily note, your repos, your open GitHub work, and a map of your notes.

```sh
mkdir -p ~/.claude-codestart
cp identity.md focus.md config.env ~/.claude-codestart/
```

Then edit the three files. Anything you point at that doesn't exist is skipped, so you can start with `identity.md` and `focus.md` alone and turn on the rest later.

| File | Becomes |
| --- | --- |
| `identity.md` | **Who I am**: two or three lines that apply to every session |
| `focus.md` | **Current focus**: your top priorities, edited as they change |
| `config.env` | Turns on daily notes, repos, GitHub and the knowledge-base map |

Sample output is in [`sample-PULSE.md`](sample-PULSE.md).
